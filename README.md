<p align="center">
  <a href="https://github.com/SurfacePHP/surface"><img src="docs/banner.svg" alt="SurfacePHP Background Tasks" width="100%"></a>
</p>

<p align="center"><strong>Schedule a job on Android and collect completed job IDs when your app resumes.</strong></p>

<p align="center">
  <a href="https://packagist.org/packages/surfacephp/background-tasks"><img alt="Packagist downloads" src="https://img.shields.io/packagist/dt/surfacephp/background-tasks?style=flat-square&amp;logo=packagist"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#usage">Usage</a> ·
  <a href="src/BackgroundTasks.php">PHP API</a> ·
  <a href="https://github.com/SurfacePHP/surface/blob/main/docs/plugins.md">Plugin guide</a> ·
  <a href="LICENSE">MIT</a> ·
  <a href="#sponsors">Sponsors</a>
</p>

## Installation

```sh
composer require surfacephp/background-tasks
```

Rebuild your Android app (API 33+).

The iOS development backend groups pending IDs into an app refresh task.
iOS decides when it runs and may defer it indefinitely. Enable Background
Fetch in the signed app; notifications require separate permission.

## Usage

Schedule job 42 at least 15 minutes from now:

```php
use Surface\BackgroundTasks\BackgroundTasks;

$job = BackgroundTasks::schedule(42, delaySeconds: 900);
```

<details>
<summary>API notes and limitations</summary>

Deferred Android jobs with optional notification. schedule replaces the same positive job ID. Delay is a minimum in seconds, not an exact alarm. Pass a title to post a notification after granting POST_NOTIFICATIONS. drain consumes completed IDs on next foreground use. No headless PHP, reboot persistence or guaranteed timing.

- `BackgroundTasks::schedule(int $id, int $delaySeconds, string $title = '', string $body = '')`
- `BackgroundTasks::cancel(int $id)`
- `BackgroundTasks::drain()`

</details>

## Sponsors

**Fully funded by [Layeron](https://layeron.dev).** · [Open Collective](https://opencollective.com/surfacephp) · [Become a sponsor](https://github.com/SurfacePHP/surface#sponsors)


## Desktop support

Desktop: up to 256 one-shot deadlines stored under SURFACE_DATA_DIR or the user data directory keyed by SURFACE_APP_ID. Call drain on resume to consume expired IDs even after restart. Optional best-effort notifications run only while the scheduling process lives. No OS wakeup or background PHP.
