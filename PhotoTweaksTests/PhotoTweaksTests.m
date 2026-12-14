//
//  PhotoTweaksTests.m
//  PhotoTweaksTests
//

#import <XCTest/XCTest.h>
#import "PhotoTweaksCropMath.h"

@interface PhotoTweaksTests : XCTestCase
@end

@implementation PhotoTweaksTests

- (void)testFullFrameCropMatchesSourcePixels
{
    PTSize source = {2448, 3264};
    PTSize imageView = {244.8, 326.4};
    PTSize crop = {244.8, 326.4};
    PTSize output = PhotoTweaksCroppedPixelSize(source, imageView, crop, 1, 1);
    XCTAssertEqualWithAccuracy(output.width, 2448, 0.001);
    XCTAssertEqualWithAccuracy(output.height, 3264, 0.001);
}

- (void)testHalfWidthCropDoesNotStretchHeight
{
    // Issue #33: a 2448x3264 photo cropped to half the width was returned as
    // 2448x6157 because the output width was locked to the full image width.
    PTSize source = {2448, 3264};
    PTSize imageView = {244.8, 326.4};
    PTSize crop = {122.4, 326.4};
    PTSize output = PhotoTweaksCroppedPixelSize(source, imageView, crop, 1, 1);
    XCTAssertEqualWithAccuracy(output.width, 1224, 0.001);
    XCTAssertEqualWithAccuracy(output.height, 3264, 0.001);
}

- (void)testZoomReducesOutputPixels
{
    PTSize source = {1000, 500};
    PTSize imageView = {100, 50};
    PTSize crop = {100, 50};
    PTSize output = PhotoTweaksCroppedPixelSize(source, imageView, crop, 2, 2);
    XCTAssertEqualWithAccuracy(output.width, 500, 0.001);
    XCTAssertEqualWithAccuracy(output.height, 250, 0.001);
}

- (void)testRetinaSourceUsesPixelSize
{
    // A 100x100 point image at scale 3 is 300x300 pixels. The caller passes
    // pixels in, so a full-frame crop keeps them.
    PTSize source = {300, 300};
    PTSize imageView = {100, 100};
    PTSize crop = {100, 100};
    PTSize output = PhotoTweaksCroppedPixelSize(source, imageView, crop, 1, 1);
    XCTAssertEqualWithAccuracy(output.width, 300, 0.001);
    XCTAssertEqualWithAccuracy(output.height, 300, 0.001);
}

- (void)testInvalidCropSizeIsZero
{
    PTSize source = {100, 100};
    PTSize imageView = {10, 10};
    PTSize crop = {0, 10};
    PTSize output = PhotoTweaksCroppedPixelSize(source, imageView, crop, 1, 1);
    XCTAssertEqualWithAccuracy(output.width, 0, 0.001);
    XCTAssertEqualWithAccuracy(output.height, 0, 0.001);
}

- (void)testDraggingPastTheImageDoesNotCollapseTheOtherSide
{
    // Issue #4: pulling the bottom edge past the image grew the height without
    // a limit, and the follow-up fit then shrank the width toward a pixel.
    PTRect limit = {10, 20, 300, 400};
    PTRect frame = {10, 20, 300, 10000};
    PTRect clamped = PhotoTweaksClampedCropFrame(frame, limit, 60);
    XCTAssertEqualWithAccuracy(clamped.x, 10, 0.001);
    XCTAssertEqualWithAccuracy(clamped.y, 20, 0.001);
    XCTAssertEqualWithAccuracy(clamped.width, 300, 0.001);
    XCTAssertEqualWithAccuracy(clamped.height, 400, 0.001);

    PTRect again = PhotoTweaksClampedCropFrame(clamped, limit, 60);
    XCTAssertEqualWithAccuracy(again.width, clamped.width, 0.001);
    XCTAssertEqualWithAccuracy(again.height, clamped.height, 0.001);
}

- (void)testCropInsideTheLimitIsUnchanged
{
    PTRect limit = {0, 0, 300, 400};
    PTRect frame = {40, 50, 120, 160};
    PTRect clamped = PhotoTweaksClampedCropFrame(frame, limit, 60);
    XCTAssertEqualWithAccuracy(clamped.x, 40, 0.001);
    XCTAssertEqualWithAccuracy(clamped.y, 50, 0.001);
    XCTAssertEqualWithAccuracy(clamped.width, 120, 0.001);
    XCTAssertEqualWithAccuracy(clamped.height, 160, 0.001);
}

- (void)testMinimumSideIsEnforced
{
    PTRect limit = {0, 0, 300, 400};
    PTRect frame = {20, 20, 10, 400};
    PTRect clamped = PhotoTweaksClampedCropFrame(frame, limit, 60);
    XCTAssertGreaterThanOrEqual(clamped.width, 60);
    XCTAssertLessThanOrEqual(clamped.x + clamped.width, 300.001);
    XCTAssertGreaterThanOrEqual(clamped.x, -0.001);
}

- (void)testNoLimitStillEnforcesMinimumSide
{
    PTRect limit = {0, 0, 0, 0};
    PTRect frame = {5, 5, 4, 4};
    PTRect clamped = PhotoTweaksClampedCropFrame(frame, limit, 60);
    XCTAssertEqualWithAccuracy(clamped.width, 60, 0.001);
    XCTAssertEqualWithAccuracy(clamped.height, 60, 0.001);
    XCTAssertEqualWithAccuracy(clamped.x, 5, 0.001);
}

@end
