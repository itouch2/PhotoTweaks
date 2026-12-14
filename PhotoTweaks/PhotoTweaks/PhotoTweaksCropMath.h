//
//  PhotoTweaksCropMath.h
//  PhotoTweaks
//
//  Pure geometry used by the crop view and the final bitmap. No UIKit, so the
//  same functions can be exercised without a simulator.
//

#ifndef PhotoTweaksCropMath_h
#define PhotoTweaksCropMath_h

typedef struct PTSize {
    double width;
    double height;
} PTSize;

typedef struct PTRect {
    double x;
    double y;
    double width;
    double height;
} PTRect;

/// Pixel size of a crop.
///
/// `sourcePixels` is the oriented pixel size of the source (UIImage.size * scale).
/// `imageViewSize` is the unzoomed photo-content bounds, in points.
/// `cropSize` is the crop rectangle, in view points.
/// `zoomScaleX` / `zoomScaleY` are the scale factors applied to that content.
///
/// The result is 1:1 with the source pixels inside the crop. A crop that covers
/// half of the image is half the source pixels, not the full image width with a
/// stretched height.
PTSize PhotoTweaksCroppedPixelSize(PTSize sourcePixels,
                                  PTSize imageViewSize,
                                  PTSize cropSize,
                                  double zoomScaleX,
                                  double zoomScaleY);

/// Clamps a crop rectangle so it stays inside `limit` and never thinner than
/// `minimumSide`. A limit with a non-positive width or height only enforces the
/// minimum side. Pulling an edge past the image used to produce an extreme
/// aspect ratio that later collapsed every side; this keeps the other side put.
PTRect PhotoTweaksClampedCropFrame(PTRect frame, PTRect limit, double minimumSide);

#endif
