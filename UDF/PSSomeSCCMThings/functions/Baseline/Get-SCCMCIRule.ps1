function Get-SCCMCIRule {
    <#
    .SYNOPSIS
        Parses an SCCM Configuration Item's SDMPackageXML into a
        structured object that surfaces rules, settings, discovery
        scripts, and remediation scripts.

    .DESCRIPTION
        SCCM stores the body of a Configuration Item (the DCM rule
        definition, including any PowerShell discovery / remediation
        script bodies) in a lazy property called SDMPackageXML on
        SMS_ConfigurationItem. The XML follows the MS Desired
        Configuration Manager schema
        (http://schemas.microsoft.com/SystemsCenterConfigurationManager/2009/07/10/DesiredConfiguration).

        This helper takes either a CI_ID (in which case it pulls the
        SDMPackageXML via Get-SCCMConfigurationItem
        -IncludeSDMPackageXML) or the raw SDMPackageXML string, then
        walks the digest and returns:

          - CI-level metadata (display name, description, authoring
            scope, schema wrapper type)
          - One row per Setting: the LogicalName, source type
            (Script / Registry / ...), the discovery script body
            (with its language), and the optional remediation script
            body
          - One row per Rule: severity, the expected value, the
            operator, and the LogicalName of the Setting the rule
            tests
          - Applicability rules (OperatingSystemDiscoveryRule
            operands)

        The helper looks for RemediationScriptBody in BOTH
        canonical locations the DCM schema can place it:
          - Inside the Setting's ScriptDiscoverySource (paired with
            DiscoveryScriptBody)
          - As a sibling of the Setting's ScriptDiscoverySource
            (ScriptRemediationSource)
          - As a child of the Rule (when the remediation is
            scoped to a specific rule)
        Whichever exists wins; the others are $null.

        Source types known and deeply parsed today:
          - Script   : DiscoveryScript / RemediationScript bodies
                       (with their language) come back as dedicated
                       fields.
          - Registry : Hive / Key / ValueName / Depth /
                       CreateMissingPath / Is64Bit come back as
                       entries of the $Details hashtable.
          - File / Folder : these live OUTSIDE <Settings> in the
                       DCM schema - they are direct children of
                       <Parts>. The helper walks <Parts> as well so
                       Path / Filter / SearchDepth surface in
                       $Details and the rule's SettingReference
                       resolves to the synthesised entry.
          - Wql      : Namespace / Class / Property / Query in
                       $Details.
          - Unknown source kinds fall back to a generic capture of
                       every attribute and every text-only child
                       into $Details so something useful renders
                       even when a new schema appears.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI. Only used
        in the -CIID parameter set.

    .PARAMETER CIID
        CI_ID to fetch via Get-SCCMConfigurationItem -IncludeSDMPackageXML.

    .PARAMETER SDMPackageXML
        Raw SDMPackageXML string (when the caller already pulled
        the CI and wants to avoid the extra round trip).

    .OUTPUTS
        Single [PSCustomObject] per CI, or $null when the XML is
        missing/empty:
            CIType         : root wrapper element name (typically
                             "OperatingSystem" for authored rule
                             CIs; future: "Application", "Driver", ...)
            AuthoringScopeId : MS-DCM scope identifier
            LogicalName    : MS-DCM logical name of the wrapper
            SchemaVersion  : Version attribute on the wrapper
            Name           : LocalizedDisplayName at CI level
            Description    : LocalizedDescription at CI level
            Settings       : [PSCustomObject[]] one row per
                             SimpleSetting
            Rules          : [PSCustomObject[]] one row per Rule
            Applicability  : [PSCustomObject[]] one row per
                             applicability expression

        Each Settings row:
            LogicalName, DataType, DisplayName, Description,
            SourceType, Is64Bit,
            Details                : [ordered] hashtable of
                                     source-specific key/value
                                     pairs (registry hive+key,
                                     folder path+filter, ...);
                                     empty for Script settings.
            DiscoveryScriptLang, DiscoveryScript,
            RemediationScriptLang, RemediationScript

        Each Rules row:
            Id, Severity, NonCompliantWhenSettingIsNotFound,
            DisplayName, Description, Operator,
            SettingRef (the SettingLogicalName tested),
            SettingSourceType, Method, ExpectedValue, ExpectedDataType,
            RemediationScriptLang, RemediationScript

    .EXAMPLE
        Get-SCCMCIRule -CIID 17067811

    .EXAMPLE
        $oCi = Get-SCCMConfigurationItem -CIID 17067811 -IncludeSDMPackageXML
        Get-SCCMCIRule -SDMPackageXML $oCi.SDMPackageXML

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-02, Loic Ade) - Add Registry, Wql, and File /
                             Folder source-type extraction. Registry
                             settings now expose Hive / Key /
                             ValueName / Depth / CreateMissingPath
                             via a new $Details hashtable. File /
                             Folder CIs live under <Parts> rather
                             than <Settings> in the DCM schema; the
                             helper walks that branch and synthesises
                             Setting rows so the rule's
                             SettingReference resolves consistently.
                             Unknown source kinds fall back to a
                             generic capture (every attribute, every
                             text-only child) so the audit pack still
                             surfaces something useful when a new
                             schema appears.

        1.0.0 (2026-06-01, Loic Ade) - Initial version. Parses the
                             MS-DCM digest into rules + settings +
                             remediation scripts so the CMMC export
                             can show the actual proof of automation
                             behind every compliance check.
    #>
    [CmdletBinding(DefaultParameterSetName = 'ByCIID')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCIID')]
        [int]$CIID,

        [Parameter(Mandatory, ParameterSetName = 'ByXml')]
        [AllowEmptyString()]
        [string]$SDMPackageXML
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByCIID') {
            $oCi = @(Get-SCCMConfigurationItem -SCCMAPI $SCCMAPI -CIID $CIID -IncludeSDMPackageXML) |
                Select-Object -First 1
            if (-not $oCi) { return $null }
            $SDMPackageXML = [string]$oCi.SDMPackageXML
        }
        if ([string]::IsNullOrWhiteSpace($SDMPackageXML)) { return $null }

        try {
            $oDoc = [xml]$SDMPackageXML
        } catch {
            Write-Warning "Get-SCCMCIRule : SDMPackageXML failed to parse - $($_.Exception.Message)"
            return $null
        }

        # Helper: select the first descendant whose local-name (i.e.
        # ignoring the XML namespace) matches one of the given names.
        # Namespaces in the digest split between
        # .../DesiredConfiguration and .../Rules; using local-name()
        # makes the parser robust to either / both / future namespace
        # bumps.
        $fnSel1 = {
            param($oCtx, [string[]]$Names)
            $sQ = ($Names | ForEach-Object { "local-name()='$_'" }) -join ' or '
            return $oCtx.SelectSingleNode(".//*[$sQ]")
        }
        $fnSelN = {
            param($oCtx, [string[]]$Names)
            $sQ = ($Names | ForEach-Object { "local-name()='$_'" }) -join ' or '
            return @($oCtx.SelectNodes(".//*[$sQ]"))
        }

        # Wrapper element under DesiredConfigurationDigest (e.g.
        # OperatingSystem, Application, Driver). It carries the
        # AuthoringScopeId / LogicalName / Version of the CI.
        $oWrapper = $oDoc.DocumentElement.ChildNodes |
            Where-Object { $_.NodeType -eq [System.Xml.XmlNodeType]::Element } |
            Select-Object -First 1
        if (-not $oWrapper) { return $null }

        $sCiType          = $oWrapper.LocalName
        $sAuthoringScopeId = $oWrapper.GetAttribute('AuthoringScopeId')
        $sLogicalName      = $oWrapper.GetAttribute('LogicalName')
        $sSchemaVersion    = $oWrapper.GetAttribute('Version')

        $oAnnotation       = & $fnSel1 $oWrapper @('Annotation')
        $sName             = $null
        $sDesc             = $null
        if ($oAnnotation) {
            $oDn = & $fnSel1 $oAnnotation @('DisplayName')
            if ($oDn) { $sName = $oDn.GetAttribute('Text') }
            $oDe = & $fnSel1 $oAnnotation @('Description')
            if ($oDe) { $sDesc = $oDe.GetAttribute('Text') }
        }

        # Settings ---------------------------------------------------
        # The schema can wrap settings under <RootComplexSetting>,
        # <RootCategorySetting>, etc; SelectNodes by local-name covers
        # all the variants we have to deal with today.
        #
        # Each Setting carries a normalised top-level shape (LogicalName,
        # DisplayName, SourceType, Is64Bit) plus a $Details hashtable
        # of source-specific key/value pairs (registry hive+key+valuename,
        # file path+filter, ...). Script settings keep their script
        # bodies in dedicated fields rather than in $Details so the
        # consumer can render them as <pre><code> instead of key/value
        # rows.
        #
        # Helper: collect a SimpleSetting's source-specific details
        # into a hashtable that the consumer renders generically.
        $fnExtractSourceDetails = {
            Param($oSrcNode, $sSourceKind)
            $h = [ordered]@{}
            if (-not $oSrcNode) { return $h }
            switch ($sSourceKind) {
                'Registry' {
                    # RegistryDiscoverySource: attrs Hive, Depth,
                    # CreateMissingPath, Is64Bit; children Key,
                    # ValueName.
                    foreach ($sA in @('Hive','Depth','CreateMissingPath','Is64Bit')) {
                        $v = $oSrcNode.GetAttribute($sA)
                        if ($v) { $h[$sA] = $v }
                    }
                    foreach ($sC in @('Key','ValueName')) {
                        $oC = & $fnSel1 $oSrcNode @($sC)
                        if ($oC) { $h[$sC] = $oC.InnerText }
                    }
                }
                'Wql' {
                    foreach ($sA in @('Namespace','Class','Property','Is64Bit')) {
                        $v = $oSrcNode.GetAttribute($sA)
                        if ($v) { $h[$sA] = $v }
                    }
                    $oW = & $fnSel1 $oSrcNode @('WqlQueryBody','QueryText')
                    if ($oW) { $h['Query'] = $oW.InnerText }
                }
                default {
                    # Generic capture: surface every attribute and
                    # text-only child so unknown source types still
                    # show something useful in the report.
                    foreach ($oA in $oSrcNode.Attributes) { $h[$oA.LocalName] = $oA.Value }
                    foreach ($oC in $oSrcNode.ChildNodes) {
                        if ($oC.NodeType -eq [System.Xml.XmlNodeType]::Element -and -not $oC.HasChildNodes) { continue }
                        if ($oC.NodeType -eq [System.Xml.XmlNodeType]::Element -and $oC.ChildNodes.Count -eq 1 -and $oC.FirstChild.NodeType -eq [System.Xml.XmlNodeType]::Text) {
                            $h[$oC.LocalName] = $oC.InnerText
                        }
                    }
                }
            }
            return $h
        }

        $aSettings = New-Object 'System.Collections.Generic.List[psobject]'
        $aSimple   = & $fnSelN $oWrapper @('SimpleSetting')
        foreach ($oS in $aSimple) {
            $oSetting = [PSCustomObject][ordered]@{
                LogicalName           = $oS.GetAttribute('LogicalName')
                DataType              = $oS.GetAttribute('DataType')
                DisplayName           = $null
                Description           = $null
                SourceType            = $null
                Is64Bit               = $null
                Details               = [ordered]@{}
                DiscoveryScriptLang   = $null
                DiscoveryScript       = $null
                RemediationScriptLang = $null
                RemediationScript     = $null
            }
            $oAnnoS = & $fnSel1 $oS @('Annotation')
            if ($oAnnoS) {
                $oDn = & $fnSel1 $oAnnoS @('DisplayName')
                if ($oDn) { $oSetting.DisplayName = $oDn.GetAttribute('Text') }
                $oDe = & $fnSel1 $oAnnoS @('Description')
                if ($oDe) { $oSetting.Description = $oDe.GetAttribute('Text') }
            }

            # SourceType element: ScriptDiscoverySource,
            # RegistryDiscoverySource, FileSystemDiscoverySource,
            # WqlDiscoverySource ... Tag whichever is present.
            $oSrc = $oS.ChildNodes |
                Where-Object {
                    $_.NodeType -eq [System.Xml.XmlNodeType]::Element -and
                    $_.LocalName -match 'DiscoverySource$'
                } | Select-Object -First 1
            if ($oSrc) {
                $oSetting.SourceType = $oSrc.LocalName -replace 'DiscoverySource$', ''
                $sIs64 = $oSrc.GetAttribute('Is64Bit')
                if ($sIs64) { $oSetting.Is64Bit = ($sIs64 -eq 'true') }
                # Non-script source types (Registry, Wql, ...) have
                # all their information in the source node attributes
                # and child elements - capture them into $Details.
                if ($oSetting.SourceType -ne 'Script') {
                    $oSetting.Details = & $fnExtractSourceDetails $oSrc $oSetting.SourceType
                }
            }

            # Discovery script (always under the source node when the
            # source is Script).
            $oDisco = & $fnSel1 $oS @('DiscoveryScriptBody')
            if ($oDisco) {
                $oSetting.DiscoveryScriptLang = $oDisco.GetAttribute('ScriptType')
                $oSetting.DiscoveryScript     = $oDisco.InnerText
            }

            # Remediation script: schemas put it either as a sibling
            # body inside the DiscoverySource (ScriptType=...
            # RemediationScriptBody), or as a standalone
            # ScriptRemediationSource element. Try both.
            $oRem = & $fnSel1 $oS @('RemediationScriptBody', 'ScriptRemediationSource')
            if ($oRem) {
                $oSetting.RemediationScriptLang = $oRem.GetAttribute('ScriptType')
                $oSetting.RemediationScript     = $oRem.InnerText
            }

            $aSettings.Add($oSetting)
        }

        # File / Folder settings live OUTSIDE <Settings> - they sit
        # directly under <Parts> as <File> / <Folder> elements with
        # their own LogicalName, Path, Filter, Is64Bit. The rule's
        # SettingReference points at the LogicalName here. <Settings>
        # is often the empty marker <RootComplexSetting/> on those CIs.
        $oParts = & $fnSel1 $oWrapper @('Parts')
        if ($oParts) {
            foreach ($oP in $oParts.ChildNodes) {
                if ($oP.NodeType -ne [System.Xml.XmlNodeType]::Element) { continue }
                if ($oP.LocalName -notin @('File','Folder')) { continue }
                if (-not $oP.GetAttribute('LogicalName')) { continue }

                $oSetting = [PSCustomObject][ordered]@{
                    LogicalName           = $oP.GetAttribute('LogicalName')
                    DataType              = $null
                    DisplayName           = $null
                    Description           = $null
                    SourceType            = $oP.LocalName   # 'File' or 'Folder'
                    Is64Bit               = $null
                    Details               = [ordered]@{}
                    DiscoveryScriptLang   = $null
                    DiscoveryScript       = $null
                    RemediationScriptLang = $null
                    RemediationScript     = $null
                }
                $sIs64 = $oP.GetAttribute('Is64Bit')
                if ($sIs64) { $oSetting.Is64Bit = ($sIs64 -eq 'true') }

                $oAnnoP = & $fnSel1 $oP @('Annotation')
                if ($oAnnoP) {
                    $oDn = & $fnSel1 $oAnnoP @('DisplayName')
                    if ($oDn) { $oSetting.DisplayName = $oDn.GetAttribute('Text') }
                    $oDe = & $fnSel1 $oAnnoP @('Description')
                    if ($oDe) { $oSetting.Description = $oDe.GetAttribute('Text') }
                }

                # Path (parent), Filter (file name / wildcard),
                # SearchDepth (when present) - all surface in
                # $Details so the consumer can show them as
                # key/value rows.
                foreach ($sC in @('Path','Filter','SearchDepth')) {
                    $oC = & $fnSel1 $oP @($sC)
                    if ($oC) { $oSetting.Details[$sC] = $oC.InnerText }
                }
                $aSettings.Add($oSetting)
            }
        }

        # Rules ------------------------------------------------------
        $aRules = New-Object 'System.Collections.Generic.List[psobject]'
        $aR     = & $fnSelN $oWrapper @('Rule')
        foreach ($oR in $aR) {
            # Filter out <RuleExpression> elements which also have
            # local-name "RuleExpression" but live inside applicability
            # expressions, not under Rules.
            if ($oR.LocalName -ne 'Rule') { continue }
            $oRule = [PSCustomObject][ordered]@{
                Id                                = $oR.GetAttribute('id')
                Severity                          = $oR.GetAttribute('Severity')
                NonCompliantWhenSettingIsNotFound = ($oR.GetAttribute('NonCompliantWhenSettingIsNotFound') -eq 'true')
                DisplayName                       = $null
                Description                       = $null
                Operator                          = $null
                SettingRef                        = $null
                SettingSourceType                 = $null
                Method                            = $null
                ExpectedValue                     = $null
                ExpectedDataType                  = $null
                RemediationScriptLang             = $null
                RemediationScript                 = $null
            }
            $oAnnoR = & $fnSel1 $oR @('Annotation')
            if ($oAnnoR) {
                $oDn = & $fnSel1 $oAnnoR @('DisplayName')
                if ($oDn) { $oRule.DisplayName = $oDn.GetAttribute('Text') }
                $oDe = & $fnSel1 $oAnnoR @('Description')
                if ($oDe) { $oRule.Description = $oDe.GetAttribute('Text') }
            }
            $oExpr = & $fnSel1 $oR @('Expression')
            if ($oExpr) {
                $oOp = & $fnSel1 $oExpr @('Operator')
                if ($oOp) { $oRule.Operator = $oOp.InnerText }
                $oSetRef = & $fnSel1 $oExpr @('SettingReference')
                if ($oSetRef) {
                    $oRule.SettingRef        = $oSetRef.GetAttribute('SettingLogicalName')
                    $oRule.SettingSourceType = $oSetRef.GetAttribute('SettingSourceType')
                    $oRule.Method            = $oSetRef.GetAttribute('Method')
                }
                $oConst = & $fnSel1 $oExpr @('ConstantValue')
                if ($oConst) {
                    $oRule.ExpectedValue    = $oConst.GetAttribute('Value')
                    $oRule.ExpectedDataType = $oConst.GetAttribute('DataType')
                }
            }
            # A rule-level remediation script is also possible.
            $oRulRem = & $fnSel1 $oR @('RemediationScriptBody', 'ScriptRemediationSource')
            if ($oRulRem) {
                $oRule.RemediationScriptLang = $oRulRem.GetAttribute('ScriptType')
                $oRule.RemediationScript     = $oRulRem.InnerText
            }
            $aRules.Add($oRule)
        }

        # Applicability ----------------------------------------------
        # OperatingSystemDiscoveryRule, PlatformApplicabilityCondition,
        # ApplicationDiscoveryRule, ...  Surface the operator and the
        # operands (each operand is a named expression).
        $aApplicability = New-Object 'System.Collections.Generic.List[psobject]'
        $aAppNodes = $oWrapper.ChildNodes | Where-Object {
            $_.NodeType -eq [System.Xml.XmlNodeType]::Element -and
            $_.LocalName -match 'DiscoveryRule$|ApplicabilityCondition$'
        }
        foreach ($oA in $aAppNodes) {
            $oExpr = $oA.ChildNodes | Where-Object {
                $_.NodeType -eq [System.Xml.XmlNodeType]::Element
            } | Select-Object -First 1
            if (-not $oExpr) { continue }
            $oOp = & $fnSel1 $oExpr @('Operator')
            $sOperator = if ($oOp) { $oOp.InnerText } else { $null }
            $aTargets = @(
                & $fnSelN $oExpr @('RuleExpression') | ForEach-Object {
                    $_.GetAttribute('RuleId')
                }
            )
            $aApplicability.Add([PSCustomObject][ordered]@{
                Type     = $oA.LocalName
                Operator = $sOperator
                Targets  = $aTargets
            })
        }

        return [PSCustomObject][ordered]@{
            CIType           = $sCiType
            AuthoringScopeId = $sAuthoringScopeId
            LogicalName      = $sLogicalName
            SchemaVersion    = $sSchemaVersion
            Name             = $sName
            Description      = $sDesc
            Settings         = $aSettings.ToArray()
            Rules            = $aRules.ToArray()
            Applicability    = $aApplicability.ToArray()
        }
    }
}
