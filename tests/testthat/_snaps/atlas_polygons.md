# print.brain_polygons() / prints labels, views and total points for a populated object

    Code
      print(p)
    Message
      
      -- brain_polygons --
      
      Labels: 72
      Views: inferior, lateral, medial, superior
      Total points: 6766
    Output
                           label       geometry
      1               lh_unknown <df [147 x 5]>
      2               rh_unknown <df [148 x 5]>
      3            lh_precentral <df [191 x 5]>
      4  lh_lateralorbitofrontal <df [122 x 5]>
      5      lh_superiortemporal <df [210 x 5]>
      6      lh_lateraloccipital <df [164 x 5]>
      7  lh_rostralmiddlefrontal <df [145 x 5]>
      8                lh_insula <df [169 x 5]>
      9       lh_parsopercularis  <df [82 x 5]>
      10        lh_supramarginal <df [151 x 5]>
    Message
      ... with 62 more rows

# print.brain_polygons() / prints without error for a zero-row object

    Code
      print(p)
    Message
      
      -- brain_polygons --
      
      Labels: 0
    Output
      [1] label    geometry
      <0 rows> (or 0-length row.names)

