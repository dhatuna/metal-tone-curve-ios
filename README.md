# metal-tone-curve-ios

A small iOS tone curve editor showing how to wire a SwiftUI curve canvas
to a Metal compute shader through a Clean Architecture layout.

## Demo

Recorded on iPhone 12 — [DEMO.mp4](DEMO.mp4) (about 2 min).

## What it does

- RGB master curve plus independent R / G / B curves, composed master → per-channel.
- Tap empty canvas to add a control point, drag to move, double-tap to remove. Endpoints are X-locked at 0 and 1.
- Press and hold the preview to flip back to the original image.
- Toggle between compute and fragment Metal pipelines with a live frame-time readout (`MTLCommandBuffer.gpuStartTime/gpuEndTime`, smoothed by EMA).
- Display P3 color space honored at the drawable on P3-capable screens.
- Four bundled sample photos to test against (skin, sky, mid-tones).

## How it's put together

```
App/          Composition root, @main entry, dependency container
Domain/       Pure value types and protocols, no UIKit/Metal imports
  Entities/        ToneCurve, ControlPoint, CurveChannel, CurveSet
  UseCases/        EvaluateCurveUseCase, GenerateLUTUseCase
  Repositories/    ImageRepository protocol
Data/         Concrete implementations
  Interpolation/   MonotoneCubicInterpolator, CurveLUTGenerator
  Repositories/    BundleImageRepository
  Rendering/       MetalDevice, ToneCurveRenderer, Shaders.metal
Presentation/ SwiftUI views and view model
  ToneCurveEditor/ Editor view, view model, MetalImageView, CurveCanvas
```

Dependencies flow inward: Presentation and Data both know Domain;
Domain knows nothing about them.

## Implementation notes

**Monotone cubic, not Catmull–Rom.** Tone curves must preserve the
input ordering or shadows can come out brighter than mid-tones near a
steep slope. Fritsch–Carlson clamps tangents to the radius-3 circle
after zeroing non-monotone ones, which is the standard fix and what
Photoshop/Lightroom use.

**1D RGBA texture as the LUT.** The shader looks up each channel
independently from the same 256-entry texture, so per-channel curves
fall out of the existing pipeline without changing the kernel. CPU-side
LUT generation composes `red(master(x))`, `green(master(x))`,
`blue(master(x))` into the R/G/B columns.

**Both Metal pipelines, toggleable.** Compute (`MTLComputePipelineState`)
and fragment (`MTLRenderPipelineState` with a `vertex_id`-driven
fullscreen quad) implementations share the same 1D LUT and shader math,
so the only variable is the pipeline kind. The frame-time overlay shows
`gpuEndTime - gpuStartTime` for the active path, which lets us compare
the two on the same workload and device. `CIToneCurve` was passed over
because it caps at five control points; this design lets the user add
arbitrarily many and keeps the texture format and color path explicit.

**Off-main image loading.** A 48 MP JPG decode at the top of the call
stack would block the editor on every sample switch, so the repository
runs on a detached task and `MTKTextureLoader` uses its async overload.
A stale-load guard discards the result if the selection changed mid-flight.

**Encode-into-buffer renderer API.** `ToneCurveRenderer.encode` writes
into a command buffer the caller owns, so the `MTKView` delegate can
present the same drawable in the same submission.

## Requirements

- iOS 26.2 deployment target
- Xcode with the Metal Toolchain installed (`xcodebuild -downloadComponent MetalToolchain`)
- Swift 5 language mode, project-default MainActor isolation

## Build and test

```sh
xcodebuild -project ToneCurveDemo.xcodeproj \
  -scheme ToneCurveDemo \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  test
```

Nine interpolator tests cover identity, endpoint clamping, exact
control-point pass-through, monotonicity on S-curves, flat-segment
preservation, and out-of-unit output guards.

## Adding your own sample images

Drop image sets into `ToneCurveDemo/Assets.xcassets`, then append the
asset names to `BundleImageRepository.sampleNames`. The repository
downsamples to 2048px on the long edge via `preparingThumbnail` so a
6048×8064 source decodes to a ~12 MB texture rather than 190 MB.
