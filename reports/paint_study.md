# Door wall study after 1.3.12

![Five pairs of wall crops, release on the left and test on the right](../screenshots/PaintStudy.jpg)

[Measurements](paint_study.csv) · [Released walk](roof.md)

The right column shows a material test outside the release. The test adds cool light to intact paint, a mineral deposit near the damp line and a normal change at broken edges. It leaves the exposure controller and lens alone. These changes ran together. The test cannot separate their effects.

Godot rendered the environment at five fixed views from the 1.3.12 walk. The camera used the recorded position, orientation and exposure gain at each frame number. The left column shows the released shader in the same session. Each pose had two warm-up frames. Both columns use crops from lossless 1080p stills. The camera was stationary. A label gives the time of the matching pose in the walk.

The CSV gives half-open pixel coordinates. Y uses 0.2126 R + 0.7152 G + 0.0722 B on 8-bit RGB. Each sigma column gives the median standard deviation of Y in complete square tiles of the indicated width. Tiling starts at the upper left of each rectangle.

At frame 101, the 96-pixel measure rose from 5.45 to 8.62. The 8-pixel measure rose from 3.53 to 4.02. At frame 180, mean Y rose from 63.11 to 67.78 and mean R minus B fell from −14.92 to −20.09. The wall became cooler and brighter in all five samples. The blue paint still has less variation in broad patches than the side wall in the supplied video. The two rooms have different lighting and distances to the camera. Video compression also affects small details.

Check the edge of the damp area in motion before release. These stills cannot measure shimmer or the cost of a complete walk. The timing data in the roof report apply to the released versions only.
