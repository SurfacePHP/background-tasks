# surfacephp/background-tasks

Deferred Android jobs with optional notification. schedule replaces the same positive job ID. Delay is a minimum in seconds, not an exact alarm. Pass a title to post a notification after granting POST_NOTIFICATIONS. drain consumes completed IDs on next foreground use. No headless PHP, reboot persistence or guaranteed timing.

Android 13+ · MIT. Install from a private Composer repository and rebuild the app.
Each call returns a `Surface\NativeRequest`; handle errors and cancellation.

```php
use Surface\BackgroundTasks\BackgroundTasks;
```

- `BackgroundTasks::schedule(int $id, int $delaySeconds, string $title = '', string $body = '')`
- `BackgroundTasks::cancel(int $id)`
- `BackgroundTasks::drain()`
