# HippUnfold source files

Vendored inputs for `make_hippocampal_mesh.R` and `make_hippunfold_atlas.R`,
all MIT licensed by the Khan Computational Imaging Lab (see the LICENSE files
beside them).

| File | Repository | Commit |
| --- | --- | --- |
| `tpl-avg_space-unfold_den-0p5mm_midthickness.surf.gii` | khanlab/hippunfold (`hippunfold/resources/unfold_template_hipp/`) | 544fdb6e37eb42567b1ad3c7f4901a180bdb19b8 |
| `tpl-MNI152NLin2009cAsym_hemi-{L,R}_space-T1w_den-0p5mm_label-hipp_midthickness.surf.gii` | khanlab/hippunfold-templateflow (`tpl-MNI152NLin2009cAsym/`) | 88c96348233b3264383fac9d76a3606819216a07 |
| `hemi-{L,R}_den-0p5mm_label-hipp_subfields.label.gii` | khanlab/hippunfold-templateflow | 88c96348233b3264383fac9d76a3606819216a07 |

Every file has 7262 vertices in HippUnfold's `0p5mm` vertex order, so an
index means the same place on the unfolded sheet, on the folded MNI
midthickness surface, and in the subfield labels.
