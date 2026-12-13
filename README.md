# HyperFrames Video Studio

This repository replaces the previous driving-game project with an AI-assisted motion-graphics video pipeline powered by [HyperFrames](https://github.com/heygen-com/hyperframes).

## How video production works

- The composition lives in `video/index.html`.
- Put source images, audio, and other media in `video/assets/`.
- A push to `video/` starts GitHub Actions, which installs HyperFrames, checks the composition, renders an MP4, and uploads it as the `final-video` artifact.
- You can also start a render manually from **Actions → Render HyperFrames Video → Run workflow**.

The runner uses Node.js 22 and FFmpeg. GitHub Actions usage and artifact storage are subject to GitHub account limits.

The current composition is a small animated starter, not a finished user-requested video. No paid generation APIs are configured.
