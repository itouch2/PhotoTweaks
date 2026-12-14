<p align="center"><img src="https://cloud.githubusercontent.com/assets/4316898/6525211/cef0bbce-c43d-11e4-9b64-deb65c64c683.png" height="200"/>

</p>
<h1 align="center">PhotoTweaks</h1>

PhotoTweaks is an Objective-C interface for cropping photos. The user can drag, rotate, and scale the image, then crop it. The interaction follows Photos.app on iOS 8.

The library itself stays Objective-C. Swift apps call it through the existing headers.

[![Pod Version](http://img.shields.io/cocoapods/v/PhotoTweaks.svg?style=flat)](http://cocoapods.org/?q=PhotoTweaks)
[![Platform](http://img.shields.io/cocoapods/p/PhotoTweaks.svg?style=flat)](http://cocoapods.org/?q=PhotoTweaks)
[![License](http://img.shields.io/cocoapods/l/PhotoTweaks.svg?style=flat)](https://github.com/itouch2/PhotoTweaks/blob/master/LICENSE)

## Requirements

- iOS 12.0 or later
- Xcode with the iOS 12 SDK or newer

## Usage

`PhotoTweaksViewController` crops one image: pan, rotate, and scale.

```objective-c
UIImage *image = [info objectForKey:UIImagePickerControllerOriginalImage];
PhotoTweaksViewController *photoTweaksViewController = [[PhotoTweaksViewController alloc] initWithImage:image];
photoTweaksViewController.delegate = self;
photoTweaksViewController.autoSaveToLibrary = YES;
photoTweaksViewController.maxRotationAngle = M_PI_4;
[picker pushViewController:photoTweaksViewController animated:YES];
```

`maxRotationAngle` is the maximum rotation, in radians. The default is `0.5`.

The same controller from Swift:

```swift
let controller = PhotoTweaksViewController(image: image)
controller.delegate = self
controller.autoSaveToLibrary = true
controller.maxRotationAngle = .pi / 4
navigationController?.pushViewController(controller, animated: true)
```

With CocoaPods and `use_frameworks!`, import the module. Otherwise add `#import "PhotoTweaksViewController.h"` to the bridging header.

`autoSaveToLibray` is the original property name and still works. `autoSaveToLibrary` is the same flag.

The finished image is the pixels inside the crop rectangle, not the full source stretched to the crop's aspect ratio. Zooming in produces fewer pixels. `UIImage.scale` is preserved, so a @2x or @3x source keeps its scale.

```objective-c
- (void)photoTweaksController:(PhotoTweaksViewController *)controller didFinishWithCroppedImage:(UIImage *)croppedImage
{
    [controller.navigationController dismissViewControllerAnimated:YES completion:nil];
}
```

Saving to the photo library (`autoSaveToLibrary`, the default) needs `NSPhotoLibraryAddUsageDescription` in the host app's Info.plist. Picking a photo with `UIImagePickerController` also needs `NSPhotoLibraryUsageDescription`.

## Installation

The podspec in this repository is version 1.0.5 and declares iOS 12.0. CocoaPods trunk is updated only when a release is published; until then, point the pod at this repository or drag the sources in by hand.

```ruby
pod 'PhotoTweaks', '~> 1.0.5'
```

To add it without CocoaPods, drag the `PhotoTweaks/PhotoTweaks` folder into your Xcode project. It includes the crop-math source (`PhotoTweaksCropMath.c`).

## A Quick Peek

![screenshots](https://cloud.githubusercontent.com/assets/4316898/6712965/84ab1d16-cdca-11e4-912a-f437bbb02d42.gif)

## Protip

If you present PhotoTweaks from an existing `UIImagePickerController`, set `allowsEditing = NO`. Otherwise the system crop runs before PhotoTweaks.

The controller lays itself out from the view's final bounds, including popovers and rotation. Set `maxRotationAngle`, button colors, and `autoSaveToLibrary` before the view appears.
