# ---------------------------------------------------------------------------
# Menu type correspondences for the AD module.
#
# Declares that AD concrete types also belong to generic menu tokens, so buttons
# registered on a generic token (e.g. "Computer") apply to them and render after
# the type-specific rows. Runs at module load.
# ---------------------------------------------------------------------------

Register-CLIMenuTypeAlias -Type "ADComputer" -IsAlso "Computer"
