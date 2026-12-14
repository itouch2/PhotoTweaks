//
//  PhotoTweaksCropMath.c
//  PhotoTweaks
//

#include "PhotoTweaksCropMath.h"

#include <math.h>

static double PTMax(double a, double b)
{
    return a > b ? a : b;
}

static double PTMin(double a, double b)
{
    return a < b ? a : b;
}

PTSize PhotoTweaksCroppedPixelSize(PTSize sourcePixels,
                                  PTSize imageViewSize,
                                  PTSize cropSize,
                                  double zoomScaleX,
                                  double zoomScaleY)
{
    PTSize zero = {0, 0};
    if (sourcePixels.width <= 0.0 || sourcePixels.height <= 0.0 ||
        imageViewSize.width <= 0.0 || imageViewSize.height <= 0.0 ||
        cropSize.width <= 0.0 || cropSize.height <= 0.0 ||
        zoomScaleX <= 0.0 || zoomScaleY <= 0.0) {
        return zero;
    }

    double width = cropSize.width * (sourcePixels.width / imageViewSize.width) / zoomScaleX;
    double height = cropSize.height * (sourcePixels.height / imageViewSize.height) / zoomScaleY;
    PTSize result;
    result.width = PTMax(1.0, round(width));
    result.height = PTMax(1.0, round(height));
    return result;
}

PTRect PhotoTweaksClampedCropFrame(PTRect frame, PTRect limit, double minimumSide)
{
    int hasLimit = limit.width > 0.0 && limit.height > 0.0;
    double minWidth = minimumSide;
    double minHeight = minimumSide;
    if (hasLimit) {
        minWidth = PTMin(minimumSide, limit.width);
        minHeight = PTMin(minimumSide, limit.height);
    }
    if (minWidth < 1.0) {
        minWidth = 1.0;
    }
    if (minHeight < 1.0) {
        minHeight = 1.0;
    }

    if (frame.width < minWidth) {
        frame.width = minWidth;
    }
    if (frame.height < minHeight) {
        frame.height = minHeight;
    }
    if (!hasLimit) {
        return frame;
    }

    double limitMaxX = limit.x + limit.width;
    double limitMaxY = limit.y + limit.height;

    if (frame.x + frame.width > limitMaxX) {
        frame.width -= (frame.x + frame.width) - limitMaxX;
    }
    if (frame.y + frame.height > limitMaxY) {
        frame.height -= (frame.y + frame.height) - limitMaxY;
    }
    if (frame.x < limit.x) {
        double delta = limit.x - frame.x;
        frame.x += delta;
        frame.width -= delta;
    }
    if (frame.y < limit.y) {
        double delta = limit.y - frame.y;
        frame.y += delta;
        frame.height -= delta;
    }

    if (frame.width < minWidth) {
        frame.width = minWidth;
    }
    if (frame.height < minHeight) {
        frame.height = minHeight;
    }
    if (frame.width > limit.width) {
        frame.width = limit.width;
    }
    if (frame.height > limit.height) {
        frame.height = limit.height;
    }

    if (frame.x + frame.width > limitMaxX) {
        frame.x = limitMaxX - frame.width;
    }
    if (frame.y + frame.height > limitMaxY) {
        frame.y = limitMaxY - frame.height;
    }
    if (frame.x < limit.x) {
        frame.x = limit.x;
    }
    if (frame.y < limit.y) {
        frame.y = limit.y;
    }
    return frame;
}
