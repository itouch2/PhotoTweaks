//
//  PhotoTweaksViewController.m
//  PhotoTweaks
//
//  Created by Tu You on 14/12/5.
//  Copyright (c) 2014年 Tu You. All rights reserved.
//

#import "PhotoTweaksViewController.h"
#import "PhotoTweakView.h"
#import "PhotoTweaksCropMath.h"
#import "UIColor+Tweak.h"

static PTSize PTSizeFromCGSize(CGSize size)
{
    PTSize value = {size.width, size.height};
    return value;
}

@interface PhotoTweaksViewController ()

@property (strong, nonatomic) PhotoTweakView *photoView;
@property (strong, nonatomic) UIButton *cancelButton;
@property (strong, nonatomic) UIButton *cropButton;

@end

@implementation PhotoTweaksViewController

- (instancetype)initWithImage:(UIImage *)image
{
    if (self = [super init]) {
        _image = image ?: [UIImage new];
        _autoSaveToLibray = YES;
        _maxRotationAngle = kMaxRotationAngle;
    }
    return self;
}

- (BOOL)autoSaveToLibrary
{
    return self.autoSaveToLibray;
}

- (void)setAutoSaveToLibrary:(BOOL)autoSaveToLibrary
{
    self.autoSaveToLibray = autoSaveToLibrary;
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    self.navigationController.navigationBarHidden = YES;

    self.view.clipsToBounds = YES;
    self.view.backgroundColor = [UIColor photoTweakCanvasBackgroundColor];

    [self setupSubviews];
}

- (void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    self.photoView.frame = self.view.bounds;
    [self layoutActionButtons];
}

- (void)setupSubviews
{
    self.photoView = [[PhotoTweakView alloc] initWithFrame:self.view.bounds image:self.image maxRotationAngle:self.maxRotationAngle];
    self.photoView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.photoView];

    UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    cancelBtn.titleLabel.textAlignment = NSTextAlignmentLeft;
    [cancelBtn setTitle:NSLocalizedStringFromTable(@"Cancel", @"PhotoTweaks", nil) forState:UIControlStateNormal];
    cancelBtn.titleLabel.font = [UIFont systemFontOfSize:17];
    [cancelBtn addTarget:self action:@selector(cancelBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    self.cancelButton = cancelBtn;
    [self.view addSubview:cancelBtn];

    UIButton *cropBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    cropBtn.titleLabel.textAlignment = NSTextAlignmentRight;
    [cropBtn setTitle:NSLocalizedStringFromTable(@"Done", @"PhotoTweaks", nil) forState:UIControlStateNormal];
    cropBtn.titleLabel.font = [UIFont systemFontOfSize:17];
    [cropBtn addTarget:self action:@selector(saveBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    self.cropButton = cropBtn;
    [self.view addSubview:cropBtn];

    [self applyInterfaceColors];
    [self layoutActionButtons];
}

- (void)layoutActionButtons
{
    UIEdgeInsets insets = self.view.safeAreaInsets;
    CGFloat height = 44.0;
    CGFloat width = 72.0;
    CGFloat bottom = CGRectGetHeight(self.view.bounds) - height - insets.bottom;
    self.cancelButton.frame = CGRectMake(insets.left + 8.0, bottom, width, height);
    self.cropButton.frame = CGRectMake(CGRectGetWidth(self.view.bounds) - width - insets.right - 8.0, bottom, width, height);
}

- (void)applyInterfaceColors
{
    UIColor *cancelTitleColor = self.cancelButtonTitleColor ?: [UIColor cancelButtonColor];
    UIColor *cancelHighlightTitleColor = self.cancelButtonHighlightTitleColor ?: [UIColor cancelButtonHighlightedColor];
    [self.cancelButton setTitleColor:cancelTitleColor forState:UIControlStateNormal];
    [self.cancelButton setTitleColor:cancelHighlightTitleColor forState:UIControlStateHighlighted];

    UIColor *saveButtonTitleColor = self.saveButtonTitleColor ?: [UIColor saveButtonColor];
    UIColor *saveButtonHighlightTitleColor = self.saveButtonHighlightTitleColor ?: [UIColor saveButtonHighlightedColor];
    [self.cropButton setTitleColor:saveButtonTitleColor forState:UIControlStateNormal];
    [self.cropButton setTitleColor:saveButtonHighlightTitleColor forState:UIControlStateHighlighted];

    if (self.resetButtonTitleColor) {
        [self.photoView.resetBtn setTitleColor:self.resetButtonTitleColor forState:UIControlStateNormal];
    }
    if (self.resetButtonHighlightTitleColor) {
        [self.photoView.resetBtn setTitleColor:self.resetButtonHighlightTitleColor forState:UIControlStateHighlighted];
    }
    if (self.sliderTintColor) {
        self.photoView.slider.minimumTrackTintColor = self.sliderTintColor;
        self.photoView.slider.maximumTrackTintColor = self.sliderTintColor;
    }
}

- (void)cancelBtnTapped
{
    if ([self.delegate respondsToSelector:@selector(photoTweaksControllerDidCancel:)]) {
        [self.delegate photoTweaksControllerDidCancel:self];
    }
}

- (void)saveBtnTapped
{
    if (self.image.CGImage == NULL || self.photoView.photoContentView.bounds.size.width < 1.0 ||
        self.photoView.photoContentView.bounds.size.height < 1.0) {
        return;
    }

    CGAffineTransform transform = CGAffineTransformIdentity;

    // translate
    CGPoint translation = [self.photoView photoTranslation];
    transform = CGAffineTransformTranslate(transform, translation.x, translation.y);

    // rotate
    transform = CGAffineTransformRotate(transform, self.photoView.angle);

    // scale
    CGAffineTransform t = self.photoView.photoContentView.transform;
    CGFloat xScale = sqrt(t.a * t.a + t.c * t.c);
    CGFloat yScale = sqrt(t.b * t.b + t.d * t.d);
    if (xScale < 0.01 || yScale < 0.01) {
        return;
    }
    transform = CGAffineTransformScale(transform, xScale, yScale);

    CGFloat imageScale = self.image.scale > 0.0 ? self.image.scale : 1.0;
    CGSize sourcePixels = CGSizeMake(self.image.size.width * imageScale, self.image.size.height * imageScale);
    PTSize output = PhotoTweaksCroppedPixelSize(PTSizeFromCGSize(sourcePixels),
                                               PTSizeFromCGSize(self.photoView.photoContentView.bounds.size),
                                               PTSizeFromCGSize(self.photoView.cropView.bounds.size),
                                               xScale,
                                               yScale);
    if (output.width < 1.0 || output.height < 1.0) {
        return;
    }

    CGImageRef imageRef = [self newTransformedImage:transform
                                        sourceImage:self.image.CGImage
                                         sourceSize:sourcePixels
                                  sourceOrientation:self.image.imageOrientation
                                         outputSize:CGSizeMake(output.width, output.height)
                                           cropSize:self.photoView.cropView.bounds.size
                                      imageViewSize:self.photoView.photoContentView.bounds.size];
    if (imageRef == NULL) {
        return;
    }

    UIImage *image = [UIImage imageWithCGImage:imageRef scale:imageScale orientation:UIImageOrientationUp];
    CGImageRelease(imageRef);

    if (self.autoSaveToLibray) {
        UIImageWriteToSavedPhotosAlbum(image, self, @selector(image:finishedSavingWithError:contextInfo:), nil);
    }

    if ([self.delegate respondsToSelector:@selector(photoTweaksController:didFinishWithCroppedImage:)]) {
        [self.delegate photoTweaksController:self didFinishWithCroppedImage:image];
    }
}

- (void)image:(UIImage *)image finishedSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error != nil) {
        NSLog(@"ERROR: %@", [error localizedDescription]);
    }
}

- (CGImageRef)newScaledImage:(CGImageRef)source withOrientation:(UIImageOrientation)orientation toSize:(CGSize)size withQuality:(CGInterpolationQuality)quality
{
    if (source == NULL || size.width < 1.0 || size.height < 1.0) {
        return NULL;
    }

    CGSize srcSize = size;
    CGFloat rotation = 0.0;
    BOOL flipHorizontal = NO;

    switch (orientation) {
        case UIImageOrientationUp:
            break;
        case UIImageOrientationDown:
            rotation = M_PI;
            break;
        case UIImageOrientationLeft:
            rotation = M_PI_2;
            srcSize = CGSizeMake(size.height, size.width);
            break;
        case UIImageOrientationRight:
            rotation = -M_PI_2;
            srcSize = CGSizeMake(size.height, size.width);
            break;
        case UIImageOrientationUpMirrored:
            flipHorizontal = YES;
            break;
        case UIImageOrientationDownMirrored:
            rotation = M_PI;
            flipHorizontal = YES;
            break;
        case UIImageOrientationLeftMirrored:
            rotation = M_PI_2;
            srcSize = CGSizeMake(size.height, size.width);
            flipHorizontal = YES;
            break;
        case UIImageOrientationRightMirrored:
            rotation = -M_PI_2;
            srcSize = CGSizeMake(size.height, size.width);
            flipHorizontal = YES;
            break;
    }

    CGColorSpaceRef rgbColorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL,
                                                 (size_t)size.width,
                                                 (size_t)size.height,
                                                 8,
                                                 0,
                                                 rgbColorSpace,
                                                 (CGBitmapInfo)(kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big));
    CGColorSpaceRelease(rgbColorSpace);
    if (context == NULL) {
        return NULL;
    }

    CGContextSetInterpolationQuality(context, quality);
    CGContextTranslateCTM(context, size.width / 2.0, size.height / 2.0);
    CGContextRotateCTM(context, rotation);
    if (flipHorizontal) {
        CGContextScaleCTM(context, -1.0, 1.0);
    }

    CGContextDrawImage(context, CGRectMake(-srcSize.width / 2.0,
                                           -srcSize.height / 2.0,
                                           srcSize.width,
                                           srcSize.height),
                       source);

    CGImageRef resultRef = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    return resultRef;
}

- (CGImageRef)newTransformedImage:(CGAffineTransform)transform
                      sourceImage:(CGImageRef)sourceImage
                       sourceSize:(CGSize)sourceSize
                sourceOrientation:(UIImageOrientation)sourceOrientation
                       outputSize:(CGSize)outputSize
                         cropSize:(CGSize)cropSize
                    imageViewSize:(CGSize)imageViewSize
{
    if (sourceImage == NULL || outputSize.width < 1.0 || outputSize.height < 1.0 ||
        cropSize.width < 1.0 || cropSize.height < 1.0) {
        return NULL;
    }

    // Up images are already oriented. Drawing them straight into the output
    // avoids a second full-size bitmap.
    BOOL ownsSource = NO;
    CGImageRef source = sourceImage;
    if (sourceOrientation != UIImageOrientationUp) {
        source = [self newScaledImage:sourceImage
                      withOrientation:sourceOrientation
                               toSize:sourceSize
                          withQuality:kCGInterpolationNone];
        ownsSource = YES;
        if (source == NULL) {
            return NULL;
        }
    }

    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL,
                                                 (size_t)outputSize.width,
                                                 (size_t)outputSize.height,
                                                 8,
                                                 0,
                                                 colorSpace,
                                                 (CGBitmapInfo)(kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big));
    CGColorSpaceRelease(colorSpace);
    if (context == NULL) {
        if (ownsSource) {
            CGImageRelease(source);
        }
        return NULL;
    }

    CGContextSetInterpolationQuality(context, kCGInterpolationHigh);
    CGContextSetFillColorWithColor(context, [[UIColor clearColor] CGColor]);
    CGContextFillRect(context, CGRectMake(0, 0, outputSize.width, outputSize.height));

    CGAffineTransform uiCoords = CGAffineTransformMakeScale(outputSize.width / cropSize.width,
                                                            outputSize.height / cropSize.height);
    uiCoords = CGAffineTransformTranslate(uiCoords, cropSize.width / 2.0, cropSize.height / 2.0);
    uiCoords = CGAffineTransformScale(uiCoords, 1.0, -1.0);
    CGContextConcatCTM(context, uiCoords);

    CGContextConcatCTM(context, transform);
    CGContextScaleCTM(context, 1.0, -1.0);

    CGContextDrawImage(context, CGRectMake(-imageViewSize.width / 2.0,
                                           -imageViewSize.height / 2.0,
                                           imageViewSize.width,
                                           imageViewSize.height),
                       source);

    CGImageRef resultRef = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    if (ownsSource) {
        CGImageRelease(source);
    }
    return resultRef;
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    return UIStatusBarStyleLightContent;
}

@end
