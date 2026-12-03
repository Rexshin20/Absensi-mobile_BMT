# Absensi BMT — Kode Backend API (Laravel)

Dokumen ini adalah gabungan source code backend API Absensi BMT.
Di-generate otomatis dari project Laravel di `D:\Absensi Bmt`.

## Ringkasan

- Framework: Laravel (lihat `composer.json`)
- Auth: Laravel Sanctum (Bearer token)
- Database: MySQL
- Base URL API: `/api`
- Client: aplikasi Flutter `absensi-mobile` (`lib/api.dart`)

## Endpoint API

| Method | Path | Auth | Controller |
| --- | --- | --- | --- |
| POST | /api/login | Tidak | Api\AuthController@login |
| GET | /api/me | Ya | Api\AuthController@me |
| POST | /api/logout | Ya | Api\AuthController@logout |
| POST | /api/device-token | Ya | Api\DeviceTokenController@store |
| POST | /api/attendance | Ya | Api\AttendanceController@checkIn |
| GET | /api/attendance?month=YYYY-MM | Ya | Api\AttendanceController@index |
| GET | /api/leave-types | Ya | Api\LeaveController@types |
| GET | /api/leaves | Ya | Api\LeaveController@index |
| POST | /api/leaves | Ya | Api\LeaveController@store |

## Catatan untuk AI Agent

- Semua respons memakai JSON. Field mengikuti yang dibaca `lib/api.dart` di app Flutter.
- Absen punya dua jenis: `office` (divalidasi radius kantor) dan `field` (Dinas Luar: tanpa radius, tetap wajib GPS + selfie, koordinat dan catatan lokasi disimpan di kolom `attendance_type` dan `field_note`).
- Absen hanya bisa 1x per hari, memakai selfie + koordinat GPS, dan divalidasi radius kantor.
- File di bawah ini adalah source apa adanya. Urutan: route -> controller -> model -> service -> config -> migration -> seeder.
- Folder `resources/views` (panel admin) dan asset tidak disertakan di dokumen ini; fokusnya API backend + skema database.

---

## `.env.example`

```dotenv
APP_NAME="Absensi BMT"
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://absensi-bmt.test

LOG_CHANNEL=stack
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=debug

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=absensi_bmt
DB_USERNAME=root
DB_PASSWORD=

BROADCAST_DRIVER=log
CACHE_DRIVER=file
FILESYSTEM_DISK=local
QUEUE_CONNECTION=sync
SESSION_DRIVER=file
SESSION_LIFETIME=120
# Di server HTTPS (production) wajib true. Biarkan kosong untuk HTTP lokal.
SESSION_SECURE_COOKIE=

# Token API (menit). Default 30 hari.
SANCTUM_EXPIRATION=43200

# Origin browser yang boleh memanggil API, pisahkan dengan koma.
# localhost sudah diizinkan otomatis. Contoh: https://absensi.domain-anda.com
CORS_ALLOWED_ORIGINS=

# Firebase push notification: simpan service account JSON di storage/app/firebase/
# Kosongkan untuk memakai path default tersebut (file tidak ikut repo).
FIREBASE_CREDENTIALS=

MEMCACHED_HOST=127.0.0.1

REDIS_HOST=127.0.0.1
REDIS_PASSWORD=null
REDIS_PORT=6379

MAIL_MAILER=smtp
MAIL_HOST=mailpit
MAIL_PORT=1025
MAIL_USERNAME=null
MAIL_PASSWORD=null
MAIL_ENCRYPTION=null
MAIL_FROM_ADDRESS="hello@example.com"
MAIL_FROM_NAME="${APP_NAME}"

AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=
AWS_USE_PATH_STYLE_ENDPOINT=false

PUSHER_APP_ID=
PUSHER_APP_KEY=
PUSHER_APP_SECRET=
PUSHER_HOST=
PUSHER_PORT=443
PUSHER_SCHEME=https
PUSHER_APP_CLUSTER=mt1

VITE_PUSHER_APP_KEY="${PUSHER_APP_KEY}"
VITE_PUSHER_HOST="${PUSHER_HOST}"
VITE_PUSHER_PORT="${PUSHER_PORT}"
VITE_PUSHER_SCHEME="${PUSHER_SCHEME}"
VITE_PUSHER_APP_CLUSTER="${PUSHER_APP_CLUSTER}"
```

## `composer.json`

```json
{
    "name": "laravel/laravel",
    "type": "project",
    "description": "The Laravel Framework.",
    "keywords": ["framework", "laravel"],
    "license": "MIT",
    "require": {
        "php": "^8.1",
        "barryvdh/laravel-dompdf": "^3.1",
        "guzzlehttp/guzzle": "^7.2",
        "laravel/framework": "^10.0",
        "laravel/sanctum": "^3.2",
        "laravel/tinker": "^2.8",
        "openspout/openspout": "^4.25"
    },
    "require-dev": {
        "fakerphp/faker": "^1.9.1",
        "laravel/pint": "^1.0",
        "laravel/sail": "^1.18",
        "mockery/mockery": "^1.4.4",
        "nunomaduro/collision": "^7.0",
        "phpunit/phpunit": "^10.0",
        "spatie/laravel-ignition": "^2.0"
    },
    "autoload": {
        "psr-4": {
            "App\\": "app/",
            "Database\\Factories\\": "database/factories/",
            "Database\\Seeders\\": "database/seeders/"
        }
    },
    "autoload-dev": {
        "psr-4": {
            "Tests\\": "tests/"
        }
    },
    "scripts": {
        "post-autoload-dump": [
            "Illuminate\\Foundation\\ComposerScripts::postAutoloadDump",
            "@php artisan package:discover --ansi"
        ],
        "post-update-cmd": [
            "@php artisan vendor:publish --tag=laravel-assets --ansi --force"
        ],
        "post-root-package-install": [
            "@php -r \"file_exists('.env') || copy('.env.example', '.env');\""
        ],
        "post-create-project-cmd": [
            "@php artisan key:generate --ansi"
        ]
    },
    "extra": {
        "branch-alias": {
            "dev-master": "10.x-dev"
        },
        "laravel": {
            "dont-discover": []
        }
    },
    "config": {
        "optimize-autoloader": true,
        "preferred-install": "dist",
        "sort-packages": true,
        "allow-plugins": {
            "pestphp/pest-plugin": true
        }
    },
    "minimum-stability": "stable",
    "prefer-stable": true
}
```

## `bootstrap/app.php`

```php
<?php

/*
|--------------------------------------------------------------------------
| Create The Application
|--------------------------------------------------------------------------
|
| The first thing we will do is create a new Laravel application instance
| which serves as the "glue" for all the components of Laravel, and is
| the IoC container for the system binding all of the various parts.
|
*/

$app = new Illuminate\Foundation\Application(
    $_ENV['APP_BASE_PATH'] ?? dirname(__DIR__)
);

/*
|--------------------------------------------------------------------------
| Bind Important Interfaces
|--------------------------------------------------------------------------
|
| Next, we need to bind some important interfaces into the container so
| we will be able to resolve them when needed. The kernels serve the
| incoming requests to this application from both the web and CLI.
|
*/

$app->singleton(
    Illuminate\Contracts\Http\Kernel::class,
    App\Http\Kernel::class
);

$app->singleton(
    Illuminate\Contracts\Console\Kernel::class,
    App\Console\Kernel::class
);

$app->singleton(
    Illuminate\Contracts\Debug\ExceptionHandler::class,
    App\Exceptions\Handler::class
);

/*
|--------------------------------------------------------------------------
| Return The Application
|--------------------------------------------------------------------------
|
| This script returns the application instance. The instance is given to
| the calling script so we can separate the building of the instances
| from the actual running of the application and sending responses.
|
*/

return $app;
```

## `routes/api.php`

```php
<?php

use App\Http\Controllers\Api\AttendanceController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DeviceTokenController;
use App\Http\Controllers\Api\LeaveController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::post('/device-token', [DeviceTokenController::class, 'store']);
    Route::post('/attendance', [AttendanceController::class, 'checkIn']);
    Route::get('/attendance', [AttendanceController::class, 'index']);
    Route::get('/leave-types', [LeaveController::class, 'types']);
    Route::get('/leaves', [LeaveController::class, 'index']);
    Route::post('/leaves', [LeaveController::class, 'store']);
});
```

## `routes/web.php`

```php
<?php

use App\Http\Controllers\AccountController;
use App\Http\Controllers\AttendanceController;
use App\Http\Controllers\AttendancePhotoController;
use App\Http\Controllers\AttendanceProofReportController;
use App\Http\Controllers\AttendanceReportController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\DivisionController;
use App\Http\Controllers\EmployeeController;
use App\Http\Controllers\ErrorPageController;
use App\Http\Controllers\HolidayController;
use App\Http\Controllers\LeaveRequestController;
use App\Http\Controllers\LeaveTypeController;
use App\Http\Controllers\OfficeLocationController;
use App\Http\Controllers\PageController;
use App\Http\Controllers\PositionController;
use App\Http\Controllers\WorkSettingController;
use Illuminate\Support\Facades\Route;

Route::middleware('guest')->group(function () {
    Route::get('/pages/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/pages/login', [AuthController::class, 'login'])
        ->middleware('throttle:5,1')
        ->name('login.store');
});

Route::middleware(['auth', 'admin'])->group(function () {
    Route::get('/', [PageController::class, 'dashboard'])->name('dashboard');
    Route::get('/account-settings', [PageController::class, 'accountSettings'])->name('account-settings');
    Route::get('/pages/error', [PageController::class, 'errorPage'])->name('pages.error');
    Route::get('/401', [ErrorPageController::class, 'unauthorized'])->name('errors.401');
    Route::get('/404', [ErrorPageController::class, 'notFound'])->name('errors.404');
    Route::get('/500', [ErrorPageController::class, 'serverError'])->name('errors.500');

    Route::get('/master/karyawan', [EmployeeController::class, 'index'])->name('employees.index');
    Route::post('/master/karyawan', [EmployeeController::class, 'store'])->name('employees.store');
    Route::put('/master/karyawan/{employee}', [EmployeeController::class, 'update'])->name('employees.update');
    Route::delete('/master/karyawan/{employee}', [EmployeeController::class, 'destroy'])->name('employees.destroy');

    Route::get('/master/akun', [AccountController::class, 'index'])->name('accounts.index');
    Route::post('/master/akun', [AccountController::class, 'store'])->name('accounts.store');
    Route::put('/master/akun/{account}', [AccountController::class, 'update'])->name('accounts.update');
    Route::delete('/master/akun/{account}', [AccountController::class, 'destroy'])->name('accounts.destroy');

    Route::get('/master/divisi', [DivisionController::class, 'index'])->name('divisions.index');
    Route::post('/master/divisi', [DivisionController::class, 'store'])->name('divisions.store');
    Route::put('/master/divisi/{division}', [DivisionController::class, 'update'])->name('divisions.update');
    Route::delete('/master/divisi/{division}', [DivisionController::class, 'destroy'])->name('divisions.destroy');

    Route::get('/master/jabatan', [PositionController::class, 'index'])->name('positions.index');
    Route::post('/master/jabatan', [PositionController::class, 'store'])->name('positions.store');
    Route::put('/master/jabatan/{position}', [PositionController::class, 'update'])->name('positions.update');
    Route::delete('/master/jabatan/{position}', [PositionController::class, 'destroy'])->name('positions.destroy');

    Route::get('/master/lokasi-kantor', [OfficeLocationController::class, 'index'])->name('office-locations.index');
    Route::get('/master/lokasi-kantor/resolve-peta', [OfficeLocationController::class, 'resolveMapLink'])->name('office-locations.resolve-map');
    Route::post('/master/lokasi-kantor', [OfficeLocationController::class, 'store'])->name('office-locations.store');
    Route::put('/master/lokasi-kantor/{officeLocation}', [OfficeLocationController::class, 'update'])->name('office-locations.update');
    Route::delete('/master/lokasi-kantor/{officeLocation}', [OfficeLocationController::class, 'destroy'])->name('office-locations.destroy');

    Route::get('/master/hari-libur', [HolidayController::class, 'index'])->name('holidays.index');
    Route::post('/master/hari-libur', [HolidayController::class, 'store'])->name('holidays.store');
    Route::put('/master/hari-libur/{holiday}', [HolidayController::class, 'update'])->name('holidays.update');
    Route::delete('/master/hari-libur/{holiday}', [HolidayController::class, 'destroy'])->name('holidays.destroy');

    Route::get('/master/jenis-izin', [LeaveTypeController::class, 'index'])->name('leave-types.index');
    Route::post('/master/jenis-izin', [LeaveTypeController::class, 'store'])->name('leave-types.store');
    Route::put('/master/jenis-izin/{leaveType}', [LeaveTypeController::class, 'update'])->name('leave-types.update');
    Route::delete('/master/jenis-izin/{leaveType}', [LeaveTypeController::class, 'destroy'])->name('leave-types.destroy');

    Route::get('/absensi', [AttendanceController::class, 'index'])->name('attendances.index');
    Route::post('/absensi/absen', [AttendanceController::class, 'checkIn'])->name('attendances.check-in');
    Route::get('/absensi/rekap', [AttendanceReportController::class, 'index'])->name('attendances.recap');
    Route::get('/absensi/rekap/export/{format}', [AttendanceReportController::class, 'export'])->name('attendances.recap.export');

    Route::get('/absensi/laporan-bukti', [AttendanceProofReportController::class, 'index'])->name('attendances.proof');
    Route::get('/absensi/laporan-bukti/export/pdf', [AttendanceProofReportController::class, 'export'])->name('attendances.proof.export');

    Route::get('/absensi/izin', [LeaveRequestController::class, 'index'])->name('leave-requests.index');
    Route::get('/absensi/izin/pending-count', [LeaveRequestController::class, 'pendingCount'])->name('leave-requests.pending-count');
    Route::post('/absensi/izin', [LeaveRequestController::class, 'store'])->name('leave-requests.store');
    Route::get('/absensi/izin/{leaveRequest}', [LeaveRequestController::class, 'show'])->name('leave-requests.show');
    Route::delete('/absensi/izin/{leaveRequest}', [LeaveRequestController::class, 'destroy'])->name('leave-requests.destroy');
    Route::post('/absensi/izin/{leaveRequest}/setujui', [LeaveRequestController::class, 'approve'])->name('leave-requests.approve');
    Route::post('/absensi/izin/{leaveRequest}/tolak', [LeaveRequestController::class, 'reject'])->name('leave-requests.reject');

    Route::get('/pengaturan/hari-kerja', [WorkSettingController::class, 'edit'])->name('work-settings.edit');
    Route::put('/pengaturan/hari-kerja', [WorkSettingController::class, 'update'])->name('work-settings.update');

});

Route::get('/absensi/foto/{attendance}', [AttendancePhotoController::class, 'show'])
    ->middleware('signed')
    ->name('attendance.photo');

Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth')->name('logout');

Route::get('/login', function () {
    return redirect()->route('login');
})->name('login.alias');
```

## `routes/console.php`

```php
<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

/*
|--------------------------------------------------------------------------
| Console Routes
|--------------------------------------------------------------------------
|
| This file is where you may define all of your Closure based console
| commands. Each Closure is bound to a command instance allowing a
| simple approach to interacting with each command's IO methods.
|
*/

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');
```

## `app/Console/Kernel.php`

```php
<?php

namespace App\Console;

use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * Define the application's command schedule.
     */
    protected function schedule(Schedule $schedule): void
    {
        $schedule->command('absensi:reminder')
            ->dailyAt('07:50')
            ->timezone(config('app.timezone'));
    }

    /**
     * Register the commands for the application.
     */
    protected function commands(): void
    {
        $this->load(__DIR__.'/Commands');

        require base_path('routes/console.php');
    }
}
```

## `app/Console/Commands/SendAbsensiReminder.php`

```php
<?php

namespace App\Console\Commands;

use App\Models\DeviceToken;
use App\Models\Holiday;
use App\Services\AttendanceService;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;

class SendAbsensiReminder extends Command
{
    protected $signature = 'absensi:reminder';

    protected $description = 'Kirim pengingat absen lewat Firebase ke karyawan yang belum absen.';

    public function handle(): int
    {
        $now = now();
        $today = $now->toDateString();

        $isHoliday = Holiday::where('start_date', '<=', $today)
            ->where(function ($query) use ($today) {
                $query->whereNull('end_date')->orWhere('end_date', '>=', $today);
            })
            ->exists();

        if ($isHoliday) {
            return self::SUCCESS;
        }

        $credentialsPath = config('services.firebase.credentials');

        if (! is_string($credentialsPath) || ! is_file($credentialsPath)) {
            $this->error('Kredensial Firebase belum ada: ' . $credentialsPath);

            return self::FAILURE;
        }

        $credentials = json_decode((string) file_get_contents($credentialsPath), true);

        if (! is_array($credentials)
            || empty($credentials['project_id'])
            || empty($credentials['client_email'])
            || empty($credentials['private_key'])) {
            $this->error('Format kredensial Firebase tidak valid.');

            return self::FAILURE;
        }

        $tokens = DeviceToken::query()
            ->with(['user.employee.officeLocation', 'user.employee.officeLocations'])
            ->whereHas('user.employee', function ($query) use ($today) {
                $query->where('is_active', true)
                    ->whereDoesntHave('attendances', fn ($attendance) => $attendance->where('date', $today))
                    ->whereDoesntHave('leaveRequests', fn ($leave) => $leave
                        ->where('status', 'approved')
                        ->where('start_date', '<=', $today)
                        ->where('end_date', '>=', $today));
            })
            ->get()
            ->filter(function (DeviceToken $deviceToken) use ($now) {
                $employee = $deviceToken->user?->employee;

                return $employee && AttendanceService::employeeWorksOn($employee, $now);
            })
            ->values();

        if ($tokens->isEmpty()) {
            $this->info('Tidak ada perangkat yang perlu dikirimi pengingat.');

            return self::SUCCESS;
        }

        try {
            $accessToken = $this->accessToken($credentials);
        } catch (RuntimeException $exception) {
            $this->error($exception->getMessage());

            return self::FAILURE;
        }

        $sent = 0;
        $failed = 0;

        foreach ($tokens as $deviceToken) {
            $response = Http::withToken($accessToken)->post(
                "https://fcm.googleapis.com/v1/projects/{$credentials['project_id']}/messages:send",
                [
                    'message' => [
                        'token' => $deviceToken->token,
                        'notification' => [
                            'title' => 'Waktunya absen',
                            'body' => 'Kamu belum absen hari ini. Jangan lupa foto selfie dan aktifkan lokasi.',
                        ],
                        'android' => ['priority' => 'high'],
                    ],
                ]
            );

            if ($response->successful()) {
                $sent++;
                continue;
            }

            $failed++;
            $errorCode = $response->json('error.details.0.errorCode');

            if (in_array($errorCode, ['UNREGISTERED', 'INVALID_ARGUMENT'], true)) {
                $deviceToken->delete();
            }
        }

        $this->info("Pengingat terkirim: {$sent}, gagal: {$failed}.");

        return self::SUCCESS;
    }

    private function accessToken(array $credentials): string
    {
        $cacheKey = 'firebase_access_token_' . sha1((string) $credentials['client_email']);
        $cached = Cache::get($cacheKey);

        if (is_string($cached) && $cached !== '') {
            return $cached;
        }

        $issuedAt = time();
        $header = $this->base64Url((string) json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
        $claims = $this->base64Url((string) json_encode([
            'iss' => $credentials['client_email'],
            'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
            'aud' => 'https://oauth2.googleapis.com/token',
            'iat' => $issuedAt,
            'exp' => $issuedAt + 3600,
        ]));

        $signature = '';
        $signed = openssl_sign($header . '.' . $claims, $signature, $credentials['private_key'], 'sha256');

        if (! $signed) {
            throw new RuntimeException('Gagal menandatangani permintaan Firebase.');
        }

        $response = Http::asForm()->post('https://oauth2.googleapis.com/token', [
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion' => $header . '.' . $claims . '.' . $this->base64Url($signature),
        ]);

        $token = $response->json('access_token');

        if (! is_string($token) || $token === '') {
            throw new RuntimeException('Gagal mengambil token Google: ' . $response->body());
        }

        Cache::put($cacheKey, $token, now()->addMinutes(50));

        return $token;
    }

    private function base64Url(string $value): string
    {
        return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
    }
}
```

## `app/Exceptions/CheckInFailed.php`

```php
<?php

namespace App\Exceptions;

use RuntimeException;

class CheckInFailed extends RuntimeException
{
}
```

## `app/Exceptions/Handler.php`

```php
<?php

namespace App\Exceptions;

use Illuminate\Foundation\Exceptions\Handler as ExceptionHandler;
use Throwable;

class Handler extends ExceptionHandler
{
    /**
     * A list of exception types with their corresponding custom log levels.
     *
     * @var array<class-string<\Throwable>, \Psr\Log\LogLevel::*>
     */
    protected $levels = [
        //
    ];

    /**
     * A list of the exception types that are not reported.
     *
     * @var array<int, class-string<\Throwable>>
     */
    protected $dontReport = [
        //
    ];

    /**
     * A list of the inputs that are never flashed to the session on validation exceptions.
     *
     * @var array<int, string>
     */
    protected $dontFlash = [
        'current_password',
        'password',
        'password_confirmation',
    ];

    /**
     * Register the exception handling callbacks for the application.
     */
    public function register(): void
    {
        $this->reportable(function (Throwable $e) {
            //
        });
    }
}
```

## `app/Http/Kernel.php`

```php
<?php

namespace App\Http;

use Illuminate\Foundation\Http\Kernel as HttpKernel;

class Kernel extends HttpKernel
{
    /**
     * The application's global HTTP middleware stack.
     *
     * These middleware are run during every request to your application.
     *
     * @var array<int, class-string|string>
     */
    protected $middleware = [
        // \App\Http\Middleware\TrustHosts::class,
        \App\Http\Middleware\TrustProxies::class,
        \App\Http\Middleware\SecurityHeaders::class,
        \Illuminate\Http\Middleware\HandleCors::class,
        \App\Http\Middleware\PreventRequestsDuringMaintenance::class,
        \Illuminate\Foundation\Http\Middleware\ValidatePostSize::class,
        \App\Http\Middleware\TrimStrings::class,
        \Illuminate\Foundation\Http\Middleware\ConvertEmptyStringsToNull::class,
    ];

    /**
     * The application's route middleware groups.
     *
     * @var array<string, array<int, class-string|string>>
     */
    protected $middlewareGroups = [
        'web' => [
            \App\Http\Middleware\EncryptCookies::class,
            \Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse::class,
            \Illuminate\Session\Middleware\StartSession::class,
            \Illuminate\View\Middleware\ShareErrorsFromSession::class,
            \App\Http\Middleware\VerifyCsrfToken::class,
            \Illuminate\Routing\Middleware\SubstituteBindings::class,
        ],

        'api' => [
            // \Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
            \Illuminate\Routing\Middleware\ThrottleRequests::class.':api',
            \Illuminate\Routing\Middleware\SubstituteBindings::class,
        ],
    ];

    /**
     * The application's middleware aliases.
     *
     * Aliases may be used to conveniently assign middleware to routes and groups.
     *
     * @var array<string, class-string|string>
     */
    protected $middlewareAliases = [
        'admin' => \App\Http\Middleware\EnsureUserIsAdmin::class,
        'auth' => \App\Http\Middleware\Authenticate::class,
        'auth.basic' => \Illuminate\Auth\Middleware\AuthenticateWithBasicAuth::class,
        'auth.session' => \Illuminate\Session\Middleware\AuthenticateSession::class,
        'cache.headers' => \Illuminate\Http\Middleware\SetCacheHeaders::class,
        'can' => \Illuminate\Auth\Middleware\Authorize::class,
        'guest' => \App\Http\Middleware\RedirectIfAuthenticated::class,
        'password.confirm' => \Illuminate\Auth\Middleware\RequirePassword::class,
        'signed' => \App\Http\Middleware\ValidateSignature::class,
        'throttle' => \Illuminate\Routing\Middleware\ThrottleRequests::class,
        'verified' => \Illuminate\Auth\Middleware\EnsureEmailIsVerified::class,
    ];
}
```

## `app/Http/Middleware/Authenticate.php`

```php
<?php

namespace App\Http\Middleware;

use Illuminate\Auth\Middleware\Authenticate as Middleware;
use Illuminate\Http\Request;

class Authenticate extends Middleware
{
    /**
     * Get the path the user should be redirected to when they are not authenticated.
     */
    protected function redirectTo(Request $request): ?string
    {
        return $request->expectsJson() ? null : route('login');
    }
}
```

## `app/Http/Middleware/EnsureUserIsAdmin.php`

```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserIsAdmin
{
    public function handle(Request $request, Closure $next): Response
    {
        abort_unless($request->user()?->isAdmin(), 403, 'Akun ini tidak memiliki akses ke panel admin.');

        return $next($request);
    }
}
```

## `app/Http/Middleware/SecurityHeaders.php`

```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class SecurityHeaders
{
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        $response->headers->set('X-Content-Type-Options', 'nosniff');
        $response->headers->set('X-Frame-Options', 'SAMEORIGIN');
        $response->headers->set('Referrer-Policy', 'strict-origin-when-cross-origin');
        $response->headers->set('Permissions-Policy', 'geolocation=(self), camera=(self), microphone=()');
        $response->headers->remove('X-Powered-By');

        if ($request->secure()) {
            $response->headers->set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
        }

        if (! headers_sent() && function_exists('header_remove')) {
            header_remove('X-Powered-By');
        }

        return $response;
    }
}
```

## `app/Http/Controllers/Controller.php`

```php
<?php

namespace App\Http\Controllers;

use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Foundation\Validation\ValidatesRequests;
use Illuminate\Routing\Controller as BaseController;

class Controller extends BaseController
{
    use AuthorizesRequests, ValidatesRequests;
}
```

## `app/Http/Controllers/Api/AuthController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\User;
use App\Services\AttendanceService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ], [
            'email.required' => 'Email wajib diisi.',
            'email.email' => 'Format email tidak valid.',
            'password.required' => 'Password wajib diisi.',
        ]);

        $user = User::where('email', $credentials['email'])->first();

        if (! $user || ! Hash::check($credentials['password'], $user->password)) {
            return response()->json([
                'message' => 'Email atau password salah.',
            ], 422);
        }

        $user->load('employee.officeLocation', 'employee.officeLocations', 'employee.position', 'employee.division');

        if (! $user->employee) {
            return response()->json([
                'message' => 'Akun ini belum terhubung ke data karyawan. Hubungi admin.',
            ], 422);
        }

        if (! $user->employee->is_active) {
            return response()->json([
                'message' => 'Data karyawan ' . $user->employee->name . ' sudah tidak aktif.',
            ], 422);
        }

        $token = $user->createToken('android')->plainTextToken;

        return response()->json([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => $this->userPayload($user),
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user()->load('employee.officeLocation', 'employee.officeLocations', 'employee.position', 'employee.division');
        $employee = $user->employee;

        $today = Attendance::where('employee_id', $employee?->id)
            ->where('date', now()->toDateString())
            ->first();

        return response()->json([
            'user' => $this->userPayload($user),
            'work_start' => AttendanceService::workStart($employee?->officeLocation, $employee),
            'work_starts' => AttendanceService::workStarts($employee?->officeLocation, $employee),
            'work_days' => $employee
                ? AttendanceService::employeeWorkDays($employee)
                : AttendanceService::workDays(),
            'today' => $today ? [
                'date' => $today->date->format('Y-m-d'),
                'check_in_time' => $today->check_in_time->format('H:i'),
                'status' => $today->statusLabel(),
                'attendance_type' => $today->attendance_type ?? Attendance::TYPE_OFFICE,
                'type_label' => $today->typeLabel(),
                'note' => $today->field_note,
                'office' => $today->officeLocation?->name,
                'latitude' => $today->latitude,
                'longitude' => $today->longitude,
                'distance_m' => $today->distance_m,
                'source' => $today->sourceLabel(),
                'photo_url' => $today->photoUrl(),
            ] : null,
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->deviceTokens()->delete();
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Logout berhasil.']);
    }

    private function userPayload($user): array
    {
        $employee = $user->employee;

        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'employee' => $employee ? [
                'id' => $employee->id,
                'name' => $employee->name,
                'position' => $employee->position?->name,
                'division' => $employee->division?->name,
                'office' => $employee->officeLocation ? [
                    'id' => $employee->officeLocation->id,
                    'name' => $employee->officeLocation->name,
                    'latitude' => (float) $employee->officeLocation->latitude,
                    'longitude' => (float) $employee->officeLocation->longitude,
                    'radius_m' => (int) $employee->officeLocation->radius_m,
                ] : null,
            ] : null,
        ];
    }
}
```

## `app/Http/Controllers/Api/AttendanceController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\CheckInFailed;
use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\LeaveRequest;
use App\Services\AttendanceService;
use App\Support\WorkingDayCalculator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;

class AttendanceController extends Controller
{
    private const MAX_EDGE = 900;

    public function checkIn(Request $request, AttendanceService $service): JsonResponse
    {
        $data = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'type' => ['nullable', 'in:office,field'],
            'note' => ['nullable', 'string', 'max:255'],
            'photo' => ['required', 'file', 'image', 'mimes:jpg,jpeg,png', 'max:6144'],
        ], [
            'latitude.required' => 'Latitude wajib dikirim.',
            'longitude.required' => 'Longitude wajib dikirim.',
            'latitude.numeric' => 'Latitude harus berupa angka.',
            'longitude.numeric' => 'Longitude harus berupa angka.',
            'latitude.between' => 'Latitude di luar rentang yang valid.',
            'longitude.between' => 'Longitude di luar rentang yang valid.',
            'type.in' => 'Jenis absen tidak dikenal.',
            'note.max' => 'Keterangan lokasi maksimal 255 karakter.',
            'photo.required' => 'Foto selfie wajib diambil sebelum absen.',
            'photo.image' => 'Lampiran harus berupa foto.',
            'photo.mimes' => 'Format foto harus JPG atau PNG.',
            'photo.max' => 'Ukuran foto maksimal 6 MB.',
        ]);

        $employee = $request->user()->employee;

        if (! $employee) {
            return response()->json([
                'message' => 'Akun ini belum terhubung ke data karyawan. Hubungi admin.',
            ], 422);
        }

        try {
            $attendance = $service->checkIn(
                $employee,
                (float) $data['latitude'],
                (float) $data['longitude'],
                now(),
                'android',
                $data['type'] ?? Attendance::TYPE_OFFICE,
                $data['note'] ?? null
            );
        } catch (CheckInFailed $exception) {
            return response()->json(['message' => $exception->getMessage()], 422);
        }

        $photoPath = $this->storeSelfie($attendance, $request->file('photo'));

        if ($photoPath) {
            $attendance->update(['photo_path' => $photoPath]);
        }

        return response()->json([
            'message' => $attendance->isFieldDuty()
                ? 'Absen dinas luar berhasil dicatat.'
                : 'Absen berhasil dicatat.',
            'attendance' => $this->attendancePayload($attendance, $request),
            'work_start' => AttendanceService::nearestWorkStart(
                $attendance->officeLocation,
                $attendance->check_in_time,
                $employee
            ),
            'work_starts' => AttendanceService::workStarts($attendance->officeLocation, $employee),
        ], 201);
    }

    public function index(Request $request): JsonResponse
    {
        $employee = $request->user()->employee;

        if (! $employee) {
            return response()->json([
                'message' => 'Akun ini belum terhubung ke data karyawan. Hubungi admin.',
            ], 422);
        }

        $month = preg_match('/^\d{4}-\d{2}$/', (string) $request->query('month'))
            ? $request->query('month')
            : now()->format('Y-m');

        $start = Carbon::createFromFormat('Y-m-d', $month.'-01')->startOfMonth();
        $end = (clone $start)->copy()->endOfMonth();
        $workDays = AttendanceService::employeeWorkDays($employee);

        $attendances = Attendance::with('officeLocation')
            ->where('employee_id', $employee->id)
            ->whereBetween('date', [$start->toDateString(), $end->toDateString()])
            ->orderByDesc('date')
            ->get();

        $leaveDays = LeaveRequest::where('employee_id', $employee->id)
            ->where('status', 'approved')
            ->where('start_date', '<=', $end)
            ->where('end_date', '>=', $start)
            ->get()
            ->sum(fn (LeaveRequest $leave) => WorkingDayCalculator::count(
                $leave->start_date->max($start),
                $leave->end_date->min($end),
                $workDays
            ));

        return response()->json([
            'month' => $month,
            'summary' => [
                'work_days' => WorkingDayCalculator::count($start, $end, $workDays),
                'present' => $attendances->where('status', 'present')->count(),
                'late' => $attendances->where('status', 'late')->count(),
                'leave' => (int) $leaveDays,
            ],
            'records' => $attendances->map(fn (Attendance $attendance) => $this->attendancePayload($attendance, $request)),
        ]);
    }

    private function attendancePayload(Attendance $attendance, Request $request): array
    {
        return [
            'id' => $attendance->id,
            'date' => $attendance->date->format('Y-m-d'),
            'check_in_time' => $attendance->check_in_time->format('H:i'),
            'status' => $attendance->statusLabel(),
            'attendance_type' => $attendance->attendance_type ?? Attendance::TYPE_OFFICE,
            'type_label' => $attendance->typeLabel(),
            'note' => $attendance->field_note,
            'office' => $attendance->officeLocation?->name,
            'latitude' => $attendance->latitude,
            'longitude' => $attendance->longitude,
            'distance_m' => $attendance->distance_m,
            'source' => $attendance->sourceLabel(),
            'photo_url' => $attendance->photoUrl(),
        ];
    }

    private function storeSelfie(Attendance $attendance, object $file): ?string
    {
        $path = sprintf(
            'absensi/%d/%s.jpg',
            $attendance->employee_id,
            $attendance->date->format('Y-m-d')
        );

        $bytes = file_get_contents($file->getRealPath());

        if (extension_loaded('gd')) {
            $resized = $this->resizeToJpeg($bytes);
            if ($resized !== null) {
                $bytes = $resized;
            }
        }

        return Storage::disk('local')->put($path, $bytes) ? $path : null;
    }

    private function resizeToJpeg(string $bytes): ?string
    {
        $image = @imagecreatefromstring($bytes);

        if (! $image) {
            return null;
        }

        $width = imagesx($image);
        $height = imagesy($image);
        $scale = min(1, self::MAX_EDGE / max($width, $height));

        $canvas = imagescale($image, (int) round($width * $scale), (int) round($height * $scale));

        ob_start();
        imagejpeg($canvas ?: $image, null, 72);
        $out = ob_get_clean();

        imagedestroy($image);
        if ($canvas) {
            imagedestroy($canvas);
        }

        return $out === false || $out === '' ? null : $out;
    }
}
```

## `app/Http/Controllers/Api/LeaveController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\LeaveRequest;
use App\Models\LeaveType;
use App\Support\WorkingDayCalculator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class LeaveController extends Controller
{
    public function types(): JsonResponse
    {
        return response()->json([
            'leave_types' => LeaveType::where('is_active', true)
                ->orderBy('name')
                ->get(['id', 'name', 'description']),
        ]);
    }

    public function index(Request $request): JsonResponse
    {
        $employee = $request->user()->employee;

        $leaves = LeaveRequest::with('leaveType')
            ->where('employee_id', $employee?->id)
            ->orderByDesc('start_date')
            ->orderByDesc('id')
            ->limit(60)
            ->get();

        return response()->json([
            'leaves' => $leaves->map(fn (LeaveRequest $leave) => [
                'id' => $leave->id,
                'type' => $leave->leaveType?->name,
                'start_date' => $leave->start_date->format('Y-m-d'),
                'end_date' => $leave->end_date->format('Y-m-d'),
                'days' => $leave->workingDays(),
                'note' => $leave->note,
                'status' => $leave->statusLabel(),
                'reason' => $leave->rejection_reason,
            ]),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $employee = $request->user()->employee;

        if (! $employee) {
            return response()->json([
                'message' => 'Akun ini belum terhubung ke data karyawan. Hubungi admin.',
            ], 422);
        }

        $data = $request->validate([
            'leave_type_id' => ['required', Rule::exists('leave_types', 'id')->where('is_active', true)],
            'start_date' => ['required', 'date'],
            'end_date' => ['required', 'date', 'after_or_equal:start_date'],
            'note' => ['required', 'string', 'max:1000'],
        ], [
            'leave_type_id.required' => 'Jenis izin wajib dipilih.',
            'leave_type_id.exists' => 'Jenis izin tidak valid atau sudah nonaktif.',
            'start_date.required' => 'Tanggal mulai wajib diisi.',
            'start_date.date' => 'Tanggal mulai tidak valid.',
            'end_date.required' => 'Tanggal selesai wajib diisi.',
            'end_date.date' => 'Tanggal selesai tidak valid.',
            'end_date.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
            'note.required' => 'Keterangan wajib diisi.',
            'note.max' => 'Keterangan maksimal 1000 karakter.',
        ]);

        if (WorkingDayCalculator::count(
            Carbon::parse($data['start_date']),
            Carbon::parse($data['end_date'])
        ) === 0) {
            throw ValidationException::withMessages([
                'end_date' => 'Rentang tanggal tidak memiliki hari kerja. Periksa hari kerja dan hari libur kantor.',
            ]);
        }

        $leave = LeaveRequest::create([
            ...$data,
            'employee_id' => $employee->id,
            'status' => 'pending',
        ]);

        return response()->json([
            'message' => 'Pengajuan '.strtolower($leave->leaveType?->name).' dikirim, menunggu verifikasi admin.',
            'leave' => [
                'id' => $leave->id,
                'type' => $leave->leaveType?->name,
                'start_date' => $leave->start_date->format('Y-m-d'),
                'end_date' => $leave->end_date->format('Y-m-d'),
                'status' => $leave->statusLabel(),
            ],
        ], 201);
    }
}
```

## `app/Http/Controllers/Api/DeviceTokenController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DeviceToken;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DeviceTokenController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:255'],
            'platform' => ['nullable', 'string', 'in:android,ios'],
        ]);

        DeviceToken::updateOrCreate(
            ['token' => $data['token']],
            [
                'user_id' => $request->user()->id,
                'platform' => $data['platform'] ?? 'android',
            ]
        );

        return response()->json(['message' => 'Token perangkat disimpan.']);
    }
}
```

## `app/Http/Controllers/AccountController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class AccountController extends Controller
{
    public function index(Request $request): View
    {
        $accounts = User::with('employee')->orderBy('name')->get();

        $editAccount = $request->filled('edit')
            ? User::findOrFail($request->integer('edit'))
            : null;

        $linkedEmployeeIds = User::whereNotNull('employee_id')
            ->when($editAccount, fn ($query) => $query->where('id', '!=', $editAccount->id))
            ->pluck('employee_id');

        $employees = Employee::whereNotIn('id', $linkedEmployeeIds)->orderBy('name')->get();

        return view('accounts.index', compact('accounts', 'editAccount', 'employees'));
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $this->validated($request, true);
        $data['password'] = Hash::make($data['password']);

        User::create($data);

        return redirect()
            ->route('accounts.index')
            ->with('status', 'Akun berhasil ditambahkan.');
    }

    public function update(Request $request, User $account): RedirectResponse
    {
        $data = $this->validated($request, false, $account);

        if ($account->id === $request->user()->id && $data['role'] !== 'admin') {
            return back()
                ->withInput()
                ->withErrors(['role' => 'Tidak bisa mengubah role akun sendiri.']);
        }

        if ($request->filled('password')) {
            $data['password'] = Hash::make($request->input('password'));
        } else {
            unset($data['password']);
        }

        $account->update($data);

        return redirect()
            ->route('accounts.index')
            ->with('status', 'Akun berhasil diperbarui.');
    }

    public function destroy(Request $request, User $account): RedirectResponse
    {
        if ($account->id === $request->user()->id) {
            return redirect()
                ->route('accounts.index')
                ->with('error', 'Tidak bisa menghapus akun yang sedang dipakai.');
        }

        $account->delete();

        return redirect()
            ->route('accounts.index')
            ->with('status', 'Akun berhasil dihapus.');
    }

    private function validated(Request $request, bool $creating, ?User $account = null): array
    {
        return $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'email' => ['required', 'string', 'email', 'max:255', Rule::unique('users', 'email')->ignore($account?->id)],
            'password' => $creating ? ['required', 'string', 'min:8'] : ['nullable', 'string', 'min:8'],
            'role' => ['required', Rule::in(array_keys(User::ROLES))],
            'employee_id' => [
                'nullable',
                'integer',
                'exists:employees,id',
                Rule::unique('users', 'employee_id')->ignore($account?->id),
                'required_if:role,employee',
            ],
        ], [
            'name.required' => 'Nama akun wajib diisi.',
            'name.max' => 'Nama akun maksimal 100 karakter.',
            'email.required' => 'Email wajib diisi.',
            'email.email' => 'Format email tidak valid.',
            'email.unique' => 'Email sudah dipakai akun lain.',
            'password.required' => 'Password wajib diisi.',
            'password.min' => 'Password minimal 8 karakter.',
            'role.required' => 'Role wajib dipilih.',
            'role.in' => 'Role tidak valid.',
            'employee_id.exists' => 'Karyawan tidak ditemukan.',
            'employee_id.unique' => 'Karyawan tersebut sudah punya akun.',
            'employee_id.required_if' => 'Karyawan wajib dipilih untuk role karyawan.',
        ]);
    }
}
```

## `app/Http/Controllers/AttendanceController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Exceptions\CheckInFailed;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\OfficeLocation;
use App\Services\AttendanceRecapService;
use App\Services\AttendanceService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\View\View;

class AttendanceController extends Controller
{
    private const DAY_NAMES = [
        1 => 'Senin',
        2 => 'Selasa',
        3 => 'Rabu',
        4 => 'Kamis',
        5 => 'Jumat',
        6 => 'Sabtu',
        7 => 'Minggu',
    ];

    public function __construct(private readonly AttendanceService $attendanceService)
    {
    }

    public function index(Request $request): View
    {
        $validated = $request->validate([
            'date' => ['nullable', 'date'],
            'location_id' => ['nullable', 'integer', 'exists:office_locations,id'],
        ], [
            'date.date' => 'Format tanggal tidak valid.',
            'location_id.exists' => 'Lokasi kantor yang dipilih tidak ditemukan.',
        ]);

        $date = Carbon::parse($validated['date'] ?? now()->toDateString())->toDateString();
        $locationId = $validated['location_id'] ?? null;
        $selectedLocation = $locationId ? OfficeLocation::findOrFail($locationId) : null;

        $attendances = Attendance::with(['employee.position', 'officeLocation'])
            ->where('date', $date)
            ->when($locationId, fn ($query) => $query->where('office_location_id', $locationId))
            ->orderBy('check_in_time')
            ->get();

        $employeesQuery = Employee::with(['officeLocation', 'officeLocations'])
            ->where('is_active', true)
            ->when($locationId, function ($query) use ($locationId) {
                $query->where(function ($query) use ($locationId) {
                    $query->where('office_location_id', $locationId)
                        ->orWhereHas('officeLocations', fn ($query) => $query->where('office_locations.id', $locationId));
                });
            });
        $employees = (clone $employeesQuery)->orderBy('name')->get();

        $activeCount = $employeesQuery->count();
        $presentCount = $attendances->where('status', 'present')->count();
        $lateCount = $attendances->where('status', 'late')->count();
        $missingCount = max(0, $activeCount - $attendances->pluck('employee_id')->unique()->count());
        $officeLocations = OfficeLocation::orderBy('name')->get();

        $day = Carbon::parse($date);

        return view('attendances.index', [
            'date' => $date,
            'locationId' => $locationId,
            'selectedLocation' => $selectedLocation,
            'officeLocations' => $officeLocations,
            'dateLabel' => self::DAY_NAMES[$day->isoWeekday()] . ', ' . $day->format('d/m/Y'),
            'previousDate' => $day->copy()->subDay()->toDateString(),
            'nextDate' => $day->copy()->addDay()->toDateString(),
            'workStart' => AttendanceService::workStart(),
            'attendances' => $attendances,
            'employees' => $employees,
            'activeCount' => $activeCount,
            'presentCount' => $presentCount,
            'lateCount' => $lateCount,
            'missingCount' => $missingCount,
        ] + AttendanceRecapService::periodOptions());
    }

    public function checkIn(Request $request): RedirectResponse
    {
        $validated = $request->validate([
            'employee_id' => ['required', 'integer', 'exists:employees,id'],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
        ], [
            'employee_id.required' => 'Pilih karyawan yang akan absen.',
            'employee_id.exists' => 'Karyawan tidak ditemukan.',
            'latitude.required' => 'Lokasi belum terbaca. Aktifkan izin lokasi pada browser.',
            'longitude.required' => 'Lokasi belum terbaca. Aktifkan izin lokasi pada browser.',
            'latitude.numeric' => 'Koordinat lokasi tidak valid.',
            'longitude.numeric' => 'Koordinat lokasi tidak valid.',
        ]);

        $employee = Employee::with(['officeLocation', 'officeLocations'])->findOrFail($validated['employee_id']);

        try {
            $attendance = $this->attendanceService->checkIn(
                $employee,
                (float) $validated['latitude'],
                (float) $validated['longitude'],
                now(),
                'web'
            );
        } catch (CheckInFailed $exception) {
            return redirect()
                ->route('attendances.index', ['date' => now()->toDateString()])
                ->with('error', $exception->getMessage());
        }

        return redirect()
            ->route('attendances.index', ['date' => $attendance->date->format('Y-m-d')])
            ->with('status', sprintf(
                '%s absen jam %s — %s (%s m dari titik kantor).',
                $attendance->employee->name,
                $attendance->check_in_time->format('H:i'),
                $attendance->statusLabel(),
                number_format($attendance->distance_m, 0, ',', '.')
            ));
    }
}
```

## `app/Http/Controllers/AttendancePhotoController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Attendance;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class AttendancePhotoController extends Controller
{
    public function show(Attendance $attendance): StreamedResponse
    {
        $path = $attendance->photo_path;
        $disk = Storage::disk('local');

        abort_if(! $path || ! $disk->exists($path), 404);

        return $disk->response($path, null, [
            'Cache-Control' => 'private, max-age=3600',
        ]);
    }
}
```

## `app/Http/Controllers/AttendanceProofReportController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Attendance;
use App\Models\OfficeLocation;
use App\Services\AttendanceRecapService;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;

class AttendanceProofReportController extends Controller
{
    private const MONTHS = [
        1 => 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];

    private const DAY_NAMES = [
        1 => 'Senin',
        2 => 'Selasa',
        3 => 'Rabu',
        4 => 'Kamis',
        5 => 'Jumat',
        6 => 'Sabtu',
        7 => 'Minggu',
    ];

    // Rasio kotak foto di PDF (lihat .photo di proof-pdf.blade.php).
    private const PHOTO_BOX_WIDTH = 320;
    private const PHOTO_BOX_HEIGHT = 229;

    public function index(Request $request): View
    {
        return view('attendances.proof', $this->build($request) + [
            'officeLocations' => OfficeLocation::orderBy('name')->get(),
        ] + AttendanceRecapService::periodOptions());
    }

    public function export(Request $request)
    {
        $report = $this->build($request, true);

        $pdf = Pdf::loadView('attendances.proof-pdf', $report)
            ->setPaper('a4', 'landscape');

        return $pdf->download('laporan-bukti-absensi-'.$report['month'].'.pdf');
    }

    private function build(Request $request, bool $embedPhotos = false): array
    {
        $validated = $request->validate([
            'month' => ['nullable', 'regex:/^\d{4}-\d{2}$/'],
            'location_id' => ['nullable', 'integer', 'exists:office_locations,id'],
        ], [
            'month.regex' => 'Format bulan tidak valid.',
            'location_id.exists' => 'Lokasi kantor tidak ditemukan.',
        ]);

        $month = $validated['month'] ?? now()->format('Y-m');
        $start = Carbon::createFromFormat('Y-m-d', $month.'-01')->startOfMonth();
        $end = $start->copy()->endOfMonth();

        $today = Carbon::today();
        $cutoffLabel = null;

        if ($start->gt($today)) {
            $end = $start->copy()->subDay();
            $cutoffLabel = 'belum berjalan';
        } elseif ($end->gt($today)) {
            $end = $today->copy();
            $cutoffLabel = 's.d. '.$today->format('d/m/Y');
        }

        $locationId = isset($validated['location_id']) ? (int) $validated['location_id'] : null;
        $office = $locationId ? OfficeLocation::find($locationId) : null;

        $attendances = Attendance::with(['employee.position', 'employee.division', 'employee.officeLocation', 'employee.officeLocations', 'officeLocation'])
            ->whereBetween('date', [$start->toDateString(), $end->toDateString()])
            ->when($locationId, fn ($query) => $query->where('office_location_id', $locationId))
            ->orderBy('date')
            ->orderBy('check_in_time')
            ->get();

        $rows = [];
        $summary = [
            'records' => 0,
            'with_photo' => 0,
            'without_photo' => 0,
            'present' => 0,
            'late' => 0,
        ];

        foreach ($attendances as $attendance) {
            $employee = $attendance->employee;

            if (! $employee) {
                continue;
            }

            $hasPhoto = (bool) $attendance->photo_path;

            $primaryOffice = $employee->officeLocation?->name
                ?? $employee->officeLocations->first()?->name
                ?? $attendance->officeLocation?->name
                ?? 'Tanpa lokasi kantor';

            $rows[] = [
                'employee_id' => $employee->id,
                'name' => $employee->name,
                'position' => $employee->position?->name ?? 'Tanpa jabatan',
                'division' => $employee->division?->name,
                'office' => $employee->officeLocation?->name ?? $attendance->officeLocation?->name ?? '—',
                'office_key' => AttendanceRecapService::canonicalOffice($primaryOffice),
                'date' => $attendance->date->format('Y-m-d'),
                'date_label' => self::DAY_NAMES[$attendance->date->isoWeekday()].', '.$attendance->date->format('d/m/Y'),
                'time' => $attendance->check_in_time->format('H:i'),
                'status' => $attendance->statusLabel(),
                'status_key' => $attendance->status,
                'type' => $attendance->typeLabel(),
                'source' => $attendance->sourceLabel(),
                'location' => $attendance->isFieldDuty()
                    ? 'Dinas Luar'.($attendance->field_note ? ' · '.$attendance->field_note : '')
                    : ($attendance->officeLocation?->name ?? '—'),
                'distance' => number_format($attendance->distance_m, 0, ',', '.'),
                'coordinates' => number_format($attendance->latitude, 7, '.', ',')
                    .', '.number_format($attendance->longitude, 7, '.', ','),
                'photo_url' => $attendance->photoUrl(),
                'photo_data' => $embedPhotos ? $this->photoDataUri($attendance) : null,
            ];

            $summary['records']++;
            $summary['with_photo'] += $hasPhoto ? 1 : 0;
            $summary['present'] += $attendance->status === 'present' ? 1 : 0;
            $summary['late'] += $attendance->status === 'late' ? 1 : 0;
        }

        $summary['without_photo'] = $summary['records'] - $summary['with_photo'];

        usort($rows, function ($a, $b) {
            return strcasecmp($a['name'], $b['name']) ?: strcmp($a['date'], $b['date']);
        });

        $groups = [];

        foreach ($rows as $row) {
            $id = $row['employee_id'];

            if (! isset($groups[$id])) {
                $groups[$id] = [
                    'name' => $row['name'],
                    'position' => $row['position'],
                    'division' => $row['division'],
                    'office' => $row['office'],
                    'office_key' => $row['office_key'],
                    'locations' => [],
                    'records' => [],
                    'present' => 0,
                    'late' => 0,
                    'with_photo' => 0,
                    'without_photo' => 0,
                ];
            }

            $groups[$id]['records'][] = $row;

            if ($row['location'] !== '—') {
                $groups[$id]['locations'][$row['location']] = true;
            }

            $groups[$id][$row['status_key'] === 'late' ? 'late' : 'present']++;
            $groups[$id][$row['photo_url'] ? 'with_photo' : 'without_photo']++;
        }

        foreach ($groups as &$group) {
            if ($group['locations'] !== []) {
                $group['office'] = implode(', ', array_keys($group['locations']));
            }

            unset($group['locations']);
        }
        unset($group);

        $officeGroups = [];

        foreach ($groups as $group) {
            $label = $group['office_key'];

            if (! isset($officeGroups[$label])) {
                $officeGroups[$label] = [
                    'label' => $label,
                    'members' => [],
                    'summary' => [
                        'records' => 0,
                        'with_photo' => 0,
                        'without_photo' => 0,
                        'present' => 0,
                        'late' => 0,
                    ],
                ];
            }

            $officeGroups[$label]['members'][] = $group;
            $officeGroups[$label]['summary']['records'] += count($group['records']);
            $officeGroups[$label]['summary']['with_photo'] += $group['with_photo'];
            $officeGroups[$label]['summary']['without_photo'] += $group['without_photo'];
            $officeGroups[$label]['summary']['present'] += $group['present'];
            $officeGroups[$label]['summary']['late'] += $group['late'];
        }

        foreach ($officeGroups as &$officeGroup) {
            usort($officeGroup['members'], function (array $a, array $b) use ($officeGroup): int {
                $rankA = AttendanceRecapService::nameRank($a['name'], $officeGroup['label']);
                $rankB = AttendanceRecapService::nameRank($b['name'], $officeGroup['label']);

                return ($rankA <=> $rankB) ?: strcasecmp($a['name'], $b['name']);
            });
        }
        unset($officeGroup);

        usort($officeGroups, function (array $a, array $b): int {
            $rankA = AttendanceRecapService::officeRank($a['label']);
            $rankB = AttendanceRecapService::officeRank($b['label']);

            return ($rankA <=> $rankB) ?: strcasecmp($a['label'], $b['label']);
        });

        return [
            'month' => $month,
            'periodLabel' => self::MONTHS[(int) $start->month].' '.$start->year,
            'officeLabel' => $office?->name ?? 'Semua lokasi kantor',
            'locationId' => $locationId,
            'cutoffLabel' => $cutoffLabel,
            'groups' => array_values($groups),
            'officeGroups' => array_values($officeGroups),
            'summary' => $summary,
            'generatedAt' => now()->format('d/m/Y H:i'),
        ];
    }

    private function photoDataUri(Attendance $attendance): ?string
    {
        if (! $attendance->photo_path) {
            return null;
        }

        $disk = Storage::disk('local');

        if (! $disk->exists($attendance->photo_path)) {
            return null;
        }

        $bytes = $disk->get($attendance->photo_path);

        if (extension_loaded('gd')) {
            $image = @imagecreatefromstring($bytes);

            if ($image) {
                $bytes = $this->fitPhotoToBox($image);
                imagedestroy($image);
            }
        }

        return 'data:image/jpeg;base64,'.base64_encode($bytes);
    }

    /**
     * DomPDF tidak mendukung object-fit, jadi foto disesuaikan dengan rasio
     * kotak di PDF lebih dulu agar tidak gepeng. Foto diperkecil proporsional
     * lalu diletakkan di tengah kanvas dengan latar abu-abu.
     */
    private function fitPhotoToBox(\GdImage $image): string
    {
        $canvas = imagecreatetruecolor(self::PHOTO_BOX_WIDTH, self::PHOTO_BOX_HEIGHT);
        $background = imagecolorallocate($canvas, 243, 244, 246);

        imagefill($canvas, 0, 0, $background);

        $width = imagesx($image);
        $height = imagesy($image);
        $scale = min(self::PHOTO_BOX_WIDTH / $width, self::PHOTO_BOX_HEIGHT / $height);
        $targetWidth = max(1, (int) round($width * $scale));
        $targetHeight = max(1, (int) round($height * $scale));
        $x = (int) round((self::PHOTO_BOX_WIDTH - $targetWidth) / 2);
        $y = (int) round((self::PHOTO_BOX_HEIGHT - $targetHeight) / 2);

        imagecopyresampled(
            $canvas, $image,
            $x, $y, 0, 0,
            $targetWidth, $targetHeight, $width, $height
        );

        ob_start();
        imagejpeg($canvas, null, 70);
        $bytes = ob_get_clean();
        imagedestroy($canvas);

        return $bytes;
    }
}
```

## `app/Http/Controllers/AttendanceReportController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\OfficeLocation;
use App\Services\AttendanceRecapService;
use App\Support\RecapExporter;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AttendanceReportController extends Controller
{
    public function __construct(
        private readonly AttendanceRecapService $recap,
    ) {
    }

    public function index(Request $request): View
    {
        [$month, $locationId] = $this->filters($request);

        return view('attendances.recap', $this->recap->build($month, $locationId) + [
            'officeLocations' => OfficeLocation::orderBy('name')->get(),
        ]);
    }

    public function export(Request $request, string $format, RecapExporter $exporter)
    {
        abort_unless(in_array($format, ['csv', 'xlsx', 'pdf'], true), 404);

        [$month, $locationId] = $this->filters($request);
        $report = $this->recap->build($month, $locationId);

        return match ($format) {
            'csv' => $exporter->csv($report),
            'xlsx' => $exporter->xlsx($report),
            'pdf' => $exporter->pdf($report),
        };
    }

    private function filters(Request $request): array
    {
        $validated = $request->validate([
            'month' => ['nullable', 'regex:/^\d{4}-\d{2}$/'],
            'location_id' => ['nullable', 'integer', 'exists:office_locations,id'],
        ], [
            'month.regex' => 'Format bulan tidak valid.',
            'location_id.exists' => 'Lokasi kantor tidak ditemukan.',
        ]);

        return [
            $validated['month'] ?? null,
            isset($validated['location_id']) ? (int) $validated['location_id'] : null,
        ];
    }
}
```

## `app/Http/Controllers/AuthController.php`

```php
<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AuthController extends Controller
{
    public function showLogin(): View
    {
        return view('pages.auth.login');
    }

    public function login(Request $request): RedirectResponse
    {
        $credentials = $request->validate([
            'email' => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
        ]);

        if (! Auth::attempt($credentials, $request->boolean('remember'))) {
            return back()
                ->withInput($request->only('email', 'remember'))
                ->withErrors(['email' => 'Email atau password salah.']);
        }

        if (! $request->user()->isAdmin()) {
            Auth::logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();

            return back()
                ->withInput($request->only('email'))
                ->withErrors(['email' => 'Akun ini tidak memiliki akses ke panel admin.']);
        }

        $request->session()->regenerate();

        return redirect()->intended(route('dashboard'));
    }

    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();

        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}
```

## `app/Http/Controllers/DivisionController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Division;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class DivisionController extends Controller
{
    public function index(Request $request): View
    {
        $divisions = Division::orderBy('name')->get();

        $editDivision = $request->filled('edit')
            ? Division::findOrFail($request->integer('edit'))
            : null;

        return view('divisions.index', compact('divisions', 'editDivision'));
    }

    public function store(Request $request): RedirectResponse
    {
        Division::create($this->validated($request));

        return redirect()
            ->route('divisions.index')
            ->with('status', 'Divisi berhasil ditambahkan.');
    }

    public function update(Request $request, Division $division): RedirectResponse
    {
        $division->update($this->validated($request));

        return redirect()
            ->route('divisions.index')
            ->with('status', 'Divisi berhasil diperbarui.');
    }

    public function destroy(Division $division): RedirectResponse
    {
        $division->delete();

        return redirect()
            ->route('divisions.index')
            ->with('status', 'Divisi berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'description' => ['nullable', 'string', 'max:500'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'name.required' => 'Nama divisi wajib diisi.',
            'name.max' => 'Nama divisi maksimal 100 karakter.',
            'description.max' => 'Deskripsi maksimal 500 karakter.',
            'is_active.boolean' => 'Status tidak valid.',
        ]);

        $data['is_active'] = $request->boolean('is_active');

        return $data;
    }
}
```

## `app/Http/Controllers/EmployeeController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Division;
use App\Models\Employee;
use App\Models\OfficeLocation;
use App\Models\Position;
use App\Services\AttendanceService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class EmployeeController extends Controller
{
    public function index(Request $request): View
    {
        $employees = Employee::with(['position', 'division', 'officeLocation', 'officeLocations'])->orderBy('name')->get();

        $employees->each(function (Employee $employee): void {
            $employee->setAttribute(
                'work_start_labels',
                implode(' / ', AttendanceService::workStarts($employee->officeLocation, $employee))
            );
        });

        $editEmployee = $request->filled('edit')
            ? Employee::with('officeLocations')->findOrFail($request->integer('edit'))
            : null;

        $positions = Position::orderBy('name')->get();
        $divisions = Division::orderBy('name')->get();
        $locations = OfficeLocation::orderBy('name')->get();

        return view('employees.index', compact('employees', 'editEmployee', 'positions', 'divisions', 'locations'));
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $this->validated($request);
        $locationIds = $this->locationIds($data);

        unset($data['office_location_ids']);
        $data['office_location_id'] = $locationIds->first();

        $employee = Employee::create($data);
        $employee->officeLocations()->sync($locationIds->all());

        return redirect()
            ->route('employees.index')
            ->with('status', 'Karyawan berhasil ditambahkan.');
    }

    public function update(Request $request, Employee $employee): RedirectResponse
    {
        $data = $this->validated($request);
        $locationIds = $this->locationIds($data);

        unset($data['office_location_ids']);
        $data['office_location_id'] = $locationIds->contains($employee->office_location_id)
            ? $employee->office_location_id
            : $locationIds->first();

        $employee->update($data);
        $employee->officeLocations()->sync($locationIds->all());

        return redirect()
            ->route('employees.index')
            ->with('status', 'Data karyawan berhasil diperbarui.');
    }

    public function destroy(Employee $employee): RedirectResponse
    {
        $employee->delete();

        return redirect()
            ->route('employees.index')
            ->with('status', 'Karyawan berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'position_id' => ['nullable', 'integer', 'exists:positions,id'],
            'division_id' => ['nullable', 'integer', 'exists:divisions,id'],
            'office_location_id' => ['nullable', 'integer', 'exists:office_locations,id'],
            'office_location_ids' => ['nullable', 'array'],
            'office_location_ids.*' => ['integer', 'exists:office_locations,id'],
            'work_start_time' => ['nullable', 'date_format:H:i'],
            'work_start_time_2' => ['nullable', 'date_format:H:i'],
            'work_start_time_3' => ['nullable', 'date_format:H:i'],
            'phone' => ['nullable', 'string', 'max:20'],
            'join_date' => ['nullable', 'date'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'name.required' => 'Nama karyawan wajib diisi.',
            'name.max' => 'Nama karyawan maksimal 100 karakter.',
            'position_id.exists' => 'Jabatan tidak ditemukan.',
            'division_id.exists' => 'Divisi tidak ditemukan.',
            'office_location_id.exists' => 'Lokasi kantor tidak ditemukan.',
            'office_location_ids.array' => 'Daftar lokasi kantor tidak valid.',
            'office_location_ids.*.exists' => 'Salah satu lokasi kantor tidak ditemukan.',
            'work_start_time.date_format' => 'Format jam masuk pertama tidak valid.',
            'work_start_time_2.date_format' => 'Format jam masuk ke-2 tidak valid.',
            'work_start_time_3.date_format' => 'Format jam masuk ke-3 tidak valid.',
            'phone.max' => 'No. HP maksimal 20 karakter.',
            'join_date.date' => 'Tanggal masuk tidak valid.',
            'is_active.boolean' => 'Status tidak valid.',
        ]);

        $data['is_active'] = $request->boolean('is_active');

        foreach (['work_start_time', 'work_start_time_2', 'work_start_time_3'] as $field) {
            $data[$field] = $data[$field] ?: null;
        }

        return $data;
    }

    private function locationIds(array $data): \Illuminate\Support\Collection
    {
        $ids = collect($data['office_location_ids'] ?? [])
            ->filter(fn ($id) => $id !== null && $id !== '')
            ->map(fn ($id) => (int) $id)
            ->unique()
            ->values();

        if ($ids->isEmpty() && ! empty($data['office_location_id'])) {
            $ids = collect([(int) $data['office_location_id']]);
        }

        return $ids;
    }
}
```

## `app/Http/Controllers/HolidayController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Holiday;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class HolidayController extends Controller
{
    public function index(Request $request): View
    {
        $holidays = Holiday::orderBy('start_date')->get();

        $editHoliday = $request->filled('edit')
            ? Holiday::findOrFail($request->integer('edit'))
            : null;

        return view('holidays.index', compact('holidays', 'editHoliday'));
    }

    public function store(Request $request): RedirectResponse
    {
        Holiday::create($this->validated($request) + ['type' => 'nasional']);

        return redirect()
            ->route('holidays.index')
            ->with('status', 'Hari libur berhasil ditambahkan.');
    }

    public function update(Request $request, Holiday $holiday): RedirectResponse
    {
        $holiday->update($this->validated($request));

        return redirect()
            ->route('holidays.index')
            ->with('status', 'Hari libur berhasil diperbarui.');
    }

    public function destroy(Holiday $holiday): RedirectResponse
    {
        $holiday->delete();

        return redirect()
            ->route('holidays.index')
            ->with('status', 'Hari libur berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        return $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'start_date' => ['required', 'date'],
            'end_date' => ['nullable', 'date', 'after_or_equal:start_date'],
        ], [
            'name.required' => 'Nama hari libur wajib diisi.',
            'name.max' => 'Nama hari libur maksimal 100 karakter.',
            'start_date.required' => 'Tanggal wajib diisi.',
            'start_date.date' => 'Tanggal tidak valid.',
            'end_date.date' => 'Tanggal selesai tidak valid.',
            'end_date.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        ]);
    }
}
```

## `app/Http/Controllers/LeaveRequestController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\LeaveType;
use App\Support\WorkingDayCalculator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class LeaveRequestController extends Controller
{
    public function pendingCount(): JsonResponse
    {
        return response()
            ->json(['count' => LeaveRequest::where('status', 'pending')->count()])
            ->header('Cache-Control', 'no-store');
    }

    public function index(Request $request): View
    {
        $status = $request->query('status');

        if ($status !== null && ! array_key_exists($status, LeaveRequest::STATUSES)) {
            $status = null;
        }

        $leaveRequests = LeaveRequest::with(['employee', 'leaveType'])
            ->when($status, fn ($query) => $query->where('status', $status))
            ->orderByDesc('start_date')
            ->orderByDesc('id')
            ->get();

        $counts = LeaveRequest::query()
            ->selectRaw('status, COUNT(*) as total')
            ->groupBy('status')
            ->pluck('total', 'status');

        $employees = Employee::where('is_active', true)->orderBy('name')->get();
        $leaveTypes = LeaveType::where('is_active', true)->orderBy('name')->get();

        return view('leave-requests.index', compact('leaveRequests', 'counts', 'status', 'employees', 'leaveTypes'));
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $this->validated($request);

        LeaveRequest::create([
            ...$data,
            'status' => 'approved',
            'verified_by' => $request->user()->id,
            'verified_at' => now(),
        ]);

        return redirect()
            ->route('leave-requests.index')
            ->with('status', 'Izin berhasil dicatat dan langsung disetujui.');
    }

    public function show(LeaveRequest $leaveRequest): View
    {
        $leaveRequest->load(['employee.position', 'employee.division', 'leaveType', 'verifier']);

        return view('leave-requests.show', compact('leaveRequest'));
    }

    public function approve(Request $request, LeaveRequest $leaveRequest): RedirectResponse
    {
        if ($leaveRequest->status !== 'pending') {
            return redirect()
                ->route('leave-requests.show', $leaveRequest)
                ->with('error', 'Pengajuan ini sudah diverifikasi.');
        }

        $leaveRequest->update([
            'status' => 'approved',
            'verified_by' => $request->user()->id,
            'verified_at' => now(),
            'rejection_reason' => null,
        ]);

        return redirect()
            ->route('leave-requests.show', $leaveRequest)
            ->with('status', 'Pengajuan izin disetujui.');
    }

    public function reject(Request $request, LeaveRequest $leaveRequest): RedirectResponse
    {
        if ($leaveRequest->status !== 'pending') {
            return redirect()
                ->route('leave-requests.show', $leaveRequest)
                ->with('error', 'Pengajuan ini sudah diverifikasi.');
        }

        $data = $request->validate([
            'rejection_reason' => ['required', 'string', 'max:500'],
        ], [
            'rejection_reason.required' => 'Alasan penolakan wajib diisi.',
            'rejection_reason.max' => 'Alasan penolakan maksimal 500 karakter.',
        ]);

        $leaveRequest->update([
            'status' => 'rejected',
            'verified_by' => $request->user()->id,
            'verified_at' => now(),
            'rejection_reason' => $data['rejection_reason'],
        ]);

        return redirect()
            ->route('leave-requests.show', $leaveRequest)
            ->with('status', 'Pengajuan izin ditolak.');
    }

    public function destroy(LeaveRequest $leaveRequest): RedirectResponse
    {
        $leaveRequest->delete();

        return redirect()
            ->route('leave-requests.index')
            ->with('status', 'Catatan izin berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'employee_id' => ['required', Rule::exists('employees', 'id')->where('is_active', true)],
            'leave_type_id' => ['required', Rule::exists('leave_types', 'id')->where('is_active', true)],
            'start_date' => ['required', 'date'],
            'end_date' => ['required', 'date', 'after_or_equal:start_date'],
            'note' => ['nullable', 'string', 'max:1000'],
        ], [
            'employee_id.required' => 'Karyawan wajib dipilih.',
            'employee_id.exists' => 'Karyawan tidak valid atau sudah nonaktif.',
            'leave_type_id.required' => 'Jenis izin wajib dipilih.',
            'leave_type_id.exists' => 'Jenis izin tidak valid atau sudah nonaktif.',
            'start_date.required' => 'Tanggal mulai wajib diisi.',
            'start_date.date' => 'Tanggal mulai tidak valid.',
            'end_date.required' => 'Tanggal selesai wajib diisi.',
            'end_date.date' => 'Tanggal selesai tidak valid.',
            'end_date.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
            'note.max' => 'Keterangan maksimal 1000 karakter.',
        ]);

        $workingDays = WorkingDayCalculator::count(
            Carbon::parse($data['start_date']),
            Carbon::parse($data['end_date'])
        );

        if ($workingDays === 0) {
            throw ValidationException::withMessages([
                'end_date' => 'Rentang tanggal tidak memiliki hari kerja. Periksa pengaturan hari kerja dan hari libur.',
            ]);
        }

        return $data;
    }
}
```

## `app/Http/Controllers/LeaveTypeController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\LeaveType;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class LeaveTypeController extends Controller
{
    public function index(Request $request): View
    {
        $leaveTypes = LeaveType::orderBy('name')->get();

        $editLeaveType = $request->filled('edit')
            ? LeaveType::findOrFail($request->integer('edit'))
            : null;

        return view('leave-types.index', compact('leaveTypes', 'editLeaveType'));
    }

    public function store(Request $request): RedirectResponse
    {
        LeaveType::create($this->validated($request));

        return redirect()
            ->route('leave-types.index')
            ->with('status', 'Jenis izin berhasil ditambahkan.');
    }

    public function update(Request $request, LeaveType $leaveType): RedirectResponse
    {
        $leaveType->update($this->validated($request));

        return redirect()
            ->route('leave-types.index')
            ->with('status', 'Jenis izin berhasil diperbarui.');
    }

    public function destroy(LeaveType $leaveType): RedirectResponse
    {
        if ($leaveType->requests()->exists()) {
            return redirect()
                ->route('leave-types.index')
                ->with('error', 'Jenis izin tidak bisa dihapus karena sudah dipakai pada pengajuan izin.');
        }

        $leaveType->delete();

        return redirect()
            ->route('leave-types.index')
            ->with('status', 'Jenis izin berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'description' => ['nullable', 'string', 'max:500'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'name.required' => 'Nama jenis izin wajib diisi.',
            'name.max' => 'Nama jenis izin maksimal 100 karakter.',
            'description.max' => 'Deskripsi maksimal 500 karakter.',
            'is_active.boolean' => 'Status tidak valid.',
        ]);

        $data['is_active'] = $request->boolean('is_active');

        return $data;
    }
}
```

## `app/Http/Controllers/OfficeLocationController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\OfficeLocation;
use App\Services\AttendanceService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\View\View;

class OfficeLocationController extends Controller
{
    private const DAYS = [
        1 => 'Senin',
        2 => 'Selasa',
        3 => 'Rabu',
        4 => 'Kamis',
        5 => 'Jumat',
        6 => 'Sabtu',
        7 => 'Minggu',
    ];

    private const DAY_SHORT = [
        1 => 'Sen',
        2 => 'Sel',
        3 => 'Rab',
        4 => 'Kam',
        5 => 'Jum',
        6 => 'Sab',
        7 => 'Min',
    ];

    public function index(Request $request): View
    {
        $locations = OfficeLocation::orderBy('name')->get();

        $editLocation = $request->filled('edit')
            ? OfficeLocation::findOrFail($request->integer('edit'))
            : null;

        $days = self::DAYS;
        $dayShort = self::DAY_SHORT;
        $schedules = $locations->mapWithKeys(fn (OfficeLocation $location) => [
            $location->id => [
                'start' => AttendanceService::workStart($location),
                'starts' => AttendanceService::workStarts($location),
                'days' => AttendanceService::workDays($location),
            ],
        ]);

        return view('office-locations.index', compact('locations', 'editLocation', 'days', 'dayShort', 'schedules'));
    }

    public function store(Request $request): RedirectResponse
    {
        OfficeLocation::create($this->validated($request));

        return redirect()
            ->route('office-locations.index')
            ->with('status', 'Lokasi kantor berhasil ditambahkan.');
    }

    public function update(Request $request, OfficeLocation $officeLocation): RedirectResponse
    {
        $officeLocation->update($this->validated($request));

        return redirect()
            ->route('office-locations.index')
            ->with('status', 'Lokasi kantor berhasil diperbarui.');
    }

    public function destroy(OfficeLocation $officeLocation): RedirectResponse
    {
        $officeLocation->delete();

        return redirect()
            ->route('office-locations.index')
            ->with('status', 'Lokasi kantor berhasil dihapus.');
    }

    public function resolveMapLink(Request $request): JsonResponse
    {
        $data = $request->validate([
            'url' => ['required', 'string', 'max:2048', 'url'],
        ]);

        $allowedHosts = [
            'maps.app.goo.gl',
            'goo.gl',
            'google.com',
            'www.google.com',
            'maps.google.com',
            'google.co.id',
            'www.google.co.id',
            'maps.google.co.id',
        ];

        $url = $data['url'];

        for ($hop = 0; $hop < 5; $hop++) {
            $scheme = strtolower((string) parse_url($url, PHP_URL_SCHEME));
            $host = strtolower((string) parse_url($url, PHP_URL_HOST));

            if ($scheme !== 'https' || ! in_array($host, $allowedHosts, true)) {
                return response()->json(['message' => 'Link yang ditempel tidak didukung.'], 422);
            }

            $coordinates = $this->coordinatesFromUrl($url);

            if ($coordinates !== null) {
                return response()->json($coordinates);
            }

            $response = Http::withOptions(['allow_redirects' => false])
                ->timeout(8)
                ->withHeaders(['User-Agent' => 'AbsensiBMT/1.0'])
                ->get($url);

            if ($response->status() < 300 || $response->status() >= 400) {
                break;
            }

            $location = $response->header('Location');

            if (! $location) {
                break;
            }

            $url = $this->absoluteUrl($url, $location);
        }

        return response()->json([
            'message' => 'Koordinat tidak ditemukan pada link tersebut. Tempel link tempat yang sudah dibuka di Google Maps.',
        ], 422);
    }

    private function coordinatesFromUrl(string $url): ?array
    {
        $patterns = [
            '/@(-?\d{1,3}(?:\.\d+)?),(-?\d{1,3}(?:\.\d+)?)/',
            '/[?&](?:q|query|ll|center|destination)=loc:?(-?\d{1,3}(?:\.\d+)?),(-?\d{1,3}(?:\.\d+)?)/i',
            '/!3d(-?\d{1,3}(?:\.\d+)?)!4d(-?\d{1,3}(?:\.\d+)?)/',
        ];

        foreach ($patterns as $pattern) {
            if (preg_match($pattern, $url, $matches) !== 1) {
                continue;
            }

            $latitude = (float) $matches[1];
            $longitude = (float) $matches[2];

            if (abs($latitude) <= 90 && abs($longitude) <= 180) {
                return ['latitude' => $latitude, 'longitude' => $longitude];
            }
        }

        return null;
    }

    private function absoluteUrl(string $base, string $location): string
    {
        if (preg_match('~^https?://~i', $location) === 1) {
            return $location;
        }

        $parts = parse_url($base);
        $scheme = $parts['scheme'] ?? 'https';
        $host = $parts['host'] ?? '';

        if (str_starts_with($location, '//')) {
            return $scheme . ':' . $location;
        }

        if (str_starts_with($location, '/')) {
            return $scheme . '://' . $host . $location;
        }

        return $scheme . '://' . $host . '/' . ltrim($location, '/');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'address' => ['required', 'string', 'max:500'],
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'radius_m' => ['required', 'integer', 'min:10', 'max:10000'],
            'work_days' => ['nullable', 'array', 'min:1'],
            'work_days.*' => ['integer', 'between:1,7'],
            'work_start_time' => ['nullable', 'date_format:H:i'],
            'work_start_time_2' => ['nullable', 'date_format:H:i'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'name.required' => 'Nama lokasi wajib diisi.',
            'name.max' => 'Nama lokasi maksimal 100 karakter.',
            'address.required' => 'Alamat wajib diisi.',
            'address.max' => 'Alamat maksimal 500 karakter.',
            'latitude.required' => 'Latitude wajib diisi.',
            'latitude.numeric' => 'Latitude harus berupa angka.',
            'latitude.between' => 'Latitude harus di antara -90 dan 90.',
            'longitude.required' => 'Longitude wajib diisi.',
            'longitude.numeric' => 'Longitude harus berupa angka.',
            'longitude.between' => 'Longitude harus di antara -180 dan 180.',
            'radius_m.required' => 'Radius wajib diisi.',
            'radius_m.integer' => 'Radius harus berupa angka bulat.',
            'radius_m.min' => 'Radius minimal 10 meter.',
            'radius_m.max' => 'Radius maksimal 10.000 meter.',
            'work_days.array' => 'Format hari kerja tidak valid.',
            'work_days.*.integer' => 'Hari kerja tidak valid.',
            'work_days.*.between' => 'Hari kerja tidak valid.',
            'work_start_time.date_format' => 'Format jam masuk tidak valid.',
            'work_start_time_2.date_format' => 'Format jam masuk ke-2 tidak valid.',
            'is_active.boolean' => 'Status tidak valid.',
        ]);

        $days = collect($request->input('work_days', []))
            ->map(fn ($day) => (int) $day)
            ->unique()
            ->sort()
            ->values()
            ->all();

        $data['work_days'] = $days === [] ? null : $days;
        $data['work_start_time'] = $data['work_start_time'] ?? null;
        $data['work_start_time_2'] = $data['work_start_time_2'] ?: null;
        $data['is_active'] = $request->boolean('is_active');

        return $data;
    }
}
```

## `app/Http/Controllers/PositionController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Position;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class PositionController extends Controller
{
    public function index(Request $request): View
    {
        $positions = Position::orderBy('name')->get();

        $editPosition = $request->filled('edit')
            ? Position::findOrFail($request->integer('edit'))
            : null;

        return view('positions.index', compact('positions', 'editPosition'));
    }

    public function store(Request $request): RedirectResponse
    {
        Position::create($this->validated($request));

        return redirect()
            ->route('positions.index')
            ->with('status', 'Jabatan berhasil ditambahkan.');
    }

    public function update(Request $request, Position $position): RedirectResponse
    {
        $position->update($this->validated($request));

        return redirect()
            ->route('positions.index')
            ->with('status', 'Jabatan berhasil diperbarui.');
    }

    public function destroy(Position $position): RedirectResponse
    {
        $position->delete();

        return redirect()
            ->route('positions.index')
            ->with('status', 'Jabatan berhasil dihapus.');
    }

    private function validated(Request $request): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'description' => ['nullable', 'string', 'max:500'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'name.required' => 'Nama jabatan wajib diisi.',
            'name.max' => 'Nama jabatan maksimal 100 karakter.',
            'description.max' => 'Deskripsi maksimal 500 karakter.',
            'is_active.boolean' => 'Status tidak valid.',
        ]);

        $data['is_active'] = $request->boolean('is_active');

        return $data;
    }
}
```

## `app/Http/Controllers/WorkSettingController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Setting;
use App\Services\AttendanceService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class WorkSettingController extends Controller
{
    private const DAYS = [
        1 => 'Senin',
        2 => 'Selasa',
        3 => 'Rabu',
        4 => 'Kamis',
        5 => 'Jumat',
        6 => 'Sabtu',
        7 => 'Minggu',
    ];

    public function edit(): View
    {
        $workDays = collect(Setting::get('work_days', [1, 2, 3, 4, 5, 6]))
            ->map(fn ($day) => (int) $day)
            ->all();

        $workStart = Setting::get('work_start_time', AttendanceService::DEFAULT_WORK_START);

        $days = self::DAYS;

        return view('settings.work-days', compact('workDays', 'workStart', 'days'));
    }

    public function update(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'work_days' => ['required', 'array', 'min:1'],
            'work_days.*' => ['integer', 'between:1,7'],
            'work_start_time' => ['required', 'date_format:H:i'],
        ], [
            'work_days.required' => 'Pilih minimal satu hari kerja.',
            'work_days.array' => 'Format hari kerja tidak valid.',
            'work_days.min' => 'Pilih minimal satu hari kerja.',
            'work_days.*.integer' => 'Hari kerja tidak valid.',
            'work_days.*.between' => 'Hari kerja tidak valid.',
            'work_start_time.required' => 'Jam masuk wajib diisi.',
            'work_start_time.date_format' => 'Format jam masuk tidak valid.',
        ]);

        $days = collect($data['work_days'])
            ->map(fn ($day) => (int) $day)
            ->unique()
            ->sort()
            ->values()
            ->all();

        Setting::put('work_days', $days);
        Setting::put('work_start_time', $data['work_start_time']);

        return redirect()
            ->route('work-settings.edit')
            ->with('status', 'Pengaturan jam kerja berhasil disimpan.');
    }
}
```

## `app/Models/Attendance.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\URL;

class Attendance extends Model
{
    public const TYPE_OFFICE = 'office';

    public const TYPE_FIELD = 'field';

    public const STATUSES = [
        'present' => 'Hadir',
        'late' => 'Terlambat',
    ];

    public const SOURCES = [
        'web' => 'Web',
        'android' => 'Android',
    ];

    public const TYPES = [
        self::TYPE_OFFICE => 'Kantor',
        self::TYPE_FIELD => 'Dinas Luar',
    ];

    protected $fillable = [
        'employee_id',
        'office_location_id',
        'date',
        'check_in_time',
        'status',
        'attendance_type',
        'latitude',
        'longitude',
        'distance_m',
        'field_note',
        'photo_path',
        'source',
    ];

    protected $casts = [
        'date' => 'date',
        'check_in_time' => 'datetime:H:i',
        'latitude' => 'float',
        'longitude' => 'float',
        'distance_m' => 'integer',
    ];

    public function employee(): BelongsTo
    {
        return $this->belongsTo(Employee::class);
    }

    public function officeLocation(): BelongsTo
    {
        return $this->belongsTo(OfficeLocation::class);
    }

    public function statusLabel(): string
    {
        return self::STATUSES[$this->status] ?? $this->status;
    }

    public function typeLabel(): string
    {
        return self::TYPES[$this->attendance_type] ?? self::TYPES[self::TYPE_OFFICE];
    }

    public function isFieldDuty(): bool
    {
        return $this->attendance_type === self::TYPE_FIELD;
    }

    public function sourceLabel(): string
    {
        return self::SOURCES[$this->source] ?? $this->source;
    }

    public function photoUrl(): ?string
    {
        if (! $this->photo_path) {
            return null;
        }

        return URL::temporarySignedRoute(
            'attendance.photo',
            now()->addHours(6),
            ['attendance' => $this->id]
        );
    }
}
```

## `app/Models/DeviceToken.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DeviceToken extends Model
{
    protected $fillable = [
        'user_id',
        'token',
        'platform',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
```

## `app/Models/Division.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Division extends Model
{
    protected $fillable = [
        'name',
        'description',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function employees(): HasMany
    {
        return $this->hasMany(Employee::class);
    }
}
```

## `app/Models/Employee.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Collection;

class Employee extends Model
{
    protected $fillable = [
        'name',
        'position_id',
        'division_id',
        'office_location_id',
        'work_start_time',
        'work_start_time_2',
        'work_start_time_3',
        'phone',
        'join_date',
        'is_active',
    ];

    protected $casts = [
        'join_date' => 'date',
        'is_active' => 'boolean',
    ];

    public function position(): BelongsTo
    {
        return $this->belongsTo(Position::class);
    }

    public function division(): BelongsTo
    {
        return $this->belongsTo(Division::class);
    }

    public function officeLocation(): BelongsTo
    {
        return $this->belongsTo(OfficeLocation::class);
    }

    public function officeLocations(): BelongsToMany
    {
        return $this->belongsToMany(OfficeLocation::class, 'employee_office_location')->withTimestamps();
    }

    public function allowedOfficeLocations(): Collection
    {
        $locations = $this->relationLoaded('officeLocations')
            ? $this->officeLocations
            : $this->officeLocations()->get();

        if ($locations->isNotEmpty()) {
            return $locations;
        }

        return $this->officeLocation ? collect([$this->officeLocation]) : collect();
    }

    public function attendances(): HasMany
    {
        return $this->hasMany(Attendance::class);
    }

    public function leaveRequests(): HasMany
    {
        return $this->hasMany(LeaveRequest::class);
    }
}
```

## `app/Models/Holiday.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Holiday extends Model
{
    public const TYPES = [
        'nasional' => 'Libur Nasional',
        'cuti_bersama' => 'Cuti Bersama',
        'kantor' => 'Libur Kantor',
    ];

    protected $fillable = [
        'name',
        'start_date',
        'end_date',
        'type',
    ];

    protected $casts = [
        'start_date' => 'date',
        'end_date' => 'date',
    ];

    public function typeLabel(): string
    {
        return self::TYPES[$this->type] ?? $this->type;
    }
}
```

## `app/Models/LeaveRequest.php`

```php
<?php

namespace App\Models;

use App\Support\WorkingDayCalculator;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LeaveRequest extends Model
{
    public const STATUSES = [
        'pending' => 'Menunggu',
        'approved' => 'Disetujui',
        'rejected' => 'Ditolak',
    ];

    protected $fillable = [
        'employee_id',
        'leave_type_id',
        'start_date',
        'end_date',
        'note',
        'status',
        'verified_by',
        'verified_at',
        'rejection_reason',
    ];

    protected $casts = [
        'start_date' => 'date',
        'end_date' => 'date',
        'verified_at' => 'datetime',
    ];

    public function employee(): BelongsTo
    {
        return $this->belongsTo(Employee::class);
    }

    public function leaveType(): BelongsTo
    {
        return $this->belongsTo(LeaveType::class);
    }

    public function verifier(): BelongsTo
    {
        return $this->belongsTo(User::class, 'verified_by');
    }

    public function workingDays(): int
    {
        return WorkingDayCalculator::count($this->start_date, $this->end_date);
    }

    public function statusLabel(): string
    {
        return self::STATUSES[$this->status] ?? $this->status;
    }
}
```

## `app/Models/LeaveType.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LeaveType extends Model
{
    protected $fillable = [
        'name',
        'description',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function requests(): HasMany
    {
        return $this->hasMany(LeaveRequest::class);
    }
}
```

## `app/Models/OfficeLocation.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OfficeLocation extends Model
{
    protected $fillable = [
        'name',
        'address',
        'latitude',
        'longitude',
        'radius_m',
        'work_days',
        'work_start_time',
        'work_start_time_2',
        'is_active',
    ];

    protected $casts = [
        'latitude' => 'float',
        'longitude' => 'float',
        'radius_m' => 'integer',
        'work_days' => 'array',
        'is_active' => 'boolean',
    ];
}
```

## `app/Models/Position.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Position extends Model
{
    protected $fillable = [
        'name',
        'description',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function employees(): HasMany
    {
        return $this->hasMany(Employee::class);
    }
}
```

## `app/Models/Setting.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $fillable = [
        'key',
        'value',
    ];

    public static function get(string $key, mixed $default = null): mixed
    {
        $value = static::query()->where('key', $key)->value('value');

        return $value === null ? $default : json_decode($value, true);
    }

    public static function put(string $key, mixed $value): void
    {
        static::updateOrCreate(['key' => $key], ['value' => json_encode($value)]);
    }
}
```

## `app/Models/User.php`

```php
<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLES = [
        'admin' => 'Admin',
        'employee' => 'Karyawan',
    ];

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'name',
        'username',
        'email',
        'role',
        'employee_id',
        'password',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var array<int, string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
    ];

    public function employee(): BelongsTo
    {
        return $this->belongsTo(Employee::class);
    }

    public function deviceTokens(): HasMany
    {
        return $this->hasMany(DeviceToken::class);
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    public function roleLabel(): string
    {
        return self::ROLES[$this->role] ?? $this->role;
    }
}
```

## `app/Providers/AppServiceProvider.php`

```php
<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        //
    }
}
```

## `app/Providers/RouteServiceProvider.php`

```php
<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Foundation\Support\Providers\RouteServiceProvider as ServiceProvider;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Route;

class RouteServiceProvider extends ServiceProvider
{
    /**
     * The path to your application's "home" route.
     *
     * @var string
     */
    public const HOME = '/';

    /**
     * Define your route model bindings, pattern filters, and other route configuration.
     */
    public function boot(): void
    {
        RateLimiter::for('api', function (Request $request) {
            return Limit::perMinute(60)->by($request->user()?->id ?: $request->ip());
        });

        $this->routes(function () {
            Route::middleware('api')
                ->prefix('api')
                ->group(base_path('routes/api.php'));

            Route::middleware('web')
                ->group(base_path('routes/web.php'));
        });
    }
}
```

## `app/Services/AttendanceService.php`

```php
<?php

namespace App\Services;

use App\Exceptions\CheckInFailed;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\Holiday;
use App\Models\OfficeLocation;
use App\Models\Setting;
use Carbon\CarbonInterface;
use Illuminate\Support\Carbon;

class AttendanceService
{
    public const DEFAULT_WORK_START = '08:00';

    private const DAY_NAMES = [
        1 => 'Senin',
        2 => 'Selasa',
        3 => 'Rabu',
        4 => 'Kamis',
        5 => 'Jumat',
        6 => 'Sabtu',
        7 => 'Minggu',
    ];

    public static function workStart(?OfficeLocation $location = null, ?Employee $employee = null): string
    {
        return self::workStarts($location, $employee)[0]
            ?: self::locationWorkStart($location);
    }

    private static function locationWorkStart(?OfficeLocation $location): string
    {
        return $location?->work_start_time ?: Setting::get('work_start_time', self::DEFAULT_WORK_START);
    }

    /**
     * Semua jam masuk yang berlaku. Jam masuk karyawan menggantikan jam lokasi
     * bila diisi; maksimal tiga shift per karyawan (dua terakhir opsional).
     *
     * @return array<int, string>
     */
    public static function workStarts(?OfficeLocation $location = null, ?Employee $employee = null): array
    {
        $employeeStarts = array_values(array_filter([
            $employee?->work_start_time,
            $employee?->work_start_time_2,
            $employee?->work_start_time_3,
        ]));

        if ($employeeStarts !== []) {
            $starts = $employeeStarts;
        } else {
            $starts = [self::locationWorkStart($location)];

            if ($location?->work_start_time_2) {
                $starts[] = $location->work_start_time_2;
            }
        }

        $starts = array_values(array_unique($starts));
        sort($starts, SORT_STRING);

        return $starts;
    }

    /** Pilih jam masuk shift yang paling dekat dengan waktu absen (seri → shift lebih awal). */
    public static function nearestWorkStart(?OfficeLocation $location, CarbonInterface $at, ?Employee $employee = null): string
    {
        $starts = self::workStarts($location, $employee);
        $minutes = ((int) $at->format('H') * 60) + (int) $at->format('i');

        $best = $starts[0];
        $bestDistance = abs(self::minutesOfDay($best) - $minutes);

        foreach (array_slice($starts, 1) as $start) {
            $distance = abs(self::minutesOfDay($start) - $minutes);

            if ($distance < $bestDistance) {
                $best = $start;
                $bestDistance = $distance;
            }
        }

        return $best;
    }

    private static function minutesOfDay(string $time): int
    {
        [$hour, $minute] = array_pad(explode(':', $time), 2, '0');

        return ((int) $hour * 60) + (int) $minute;
    }

    public static function workDays(?OfficeLocation $location = null): array
    {
        $days = $location?->work_days;

        if (! is_array($days) || $days === []) {
            $days = Setting::get('work_days', [1, 2, 3, 4, 5, 6]);
        }

        return collect($days)
            ->map(fn ($day) => (int) $day)
            ->sort()
            ->values()
            ->all();
    }

    public static function worksOn(?OfficeLocation $location, CarbonInterface $date): bool
    {
        return in_array((int) $date->isoWeekday(), self::workDays($location), true);
    }

    public static function employeeWorksOn(Employee $employee, CarbonInterface $date): bool
    {
        return $employee->allowedOfficeLocations()->contains(
            fn (OfficeLocation $location) => self::worksOn($location, $date)
        );
    }

    public static function employeeWorkDays(Employee $employee): array
    {
        $days = $employee->allowedOfficeLocations()
            ->flatMap(fn (OfficeLocation $location) => self::workDays($location))
            ->unique()
            ->sort()
            ->values()
            ->all();

        return $days === [] ? self::workDays() : $days;
    }

    public function checkIn(
        Employee $employee,
        float $latitude,
        float $longitude,
        ?CarbonInterface $at = null,
        string $source = 'web',
        string $type = Attendance::TYPE_OFFICE,
        ?string $fieldNote = null
    ): Attendance {
        $at = Carbon::parse($at ?? now());
        $date = $at->toDateString();
        $type = $type === Attendance::TYPE_FIELD ? Attendance::TYPE_FIELD : Attendance::TYPE_OFFICE;
        $fieldNote = $type === Attendance::TYPE_FIELD
            && $fieldNote !== null
            && trim($fieldNote) !== ''
            ? trim($fieldNote)
            : null;

        if (! $employee->is_active) {
            throw new CheckInFailed('Karyawan ini sudah tidak aktif.');
        }

        $locations = $employee->allowedOfficeLocations()
            ->filter(fn (OfficeLocation $location) => $location->latitude !== null && $location->longitude !== null)
            ->values();

        if ($locations->isEmpty() && $type === Attendance::TYPE_OFFICE) {
            throw new CheckInFailed('Lokasi kantor ' . $employee->name . ' belum diatur. Hubungi admin.');
        }

        $holiday = Holiday::where('start_date', '<=', $date)
            ->where(function ($query) use ($date) {
                $query->whereNull('end_date')->orWhere('end_date', '>=', $date);
            })
            ->first();

        if ($holiday) {
            throw new CheckInFailed($holiday->typeLabel() . ': ' . $holiday->name);
        }

        if (Attendance::where('employee_id', $employee->id)->where('date', $date)->exists()) {
            throw new CheckInFailed($employee->name . ' sudah absen hari ini.');
        }

        $today = (int) $at->isoWeekday();
        $workingLocations = $locations->filter(
            fn (OfficeLocation $location) => in_array($today, self::workDays($location), true)
        );

        if ($workingLocations->isEmpty()) {
            // Karyawan tanpa kantor tetap boleh dinas luar mengikuti hari kerja global.
            if ($type === Attendance::TYPE_OFFICE || $locations->isNotEmpty()) {
                throw new CheckInFailed(self::DAY_NAMES[$today] . ' adalah hari libur kantor.');
            }

            if (! in_array($today, self::workDays(), true)) {
                throw new CheckInFailed(self::DAY_NAMES[$today] . ' adalah hari libur kantor.');
            }
        }

        $location = null;
        $distance = null;

        if ($type === Attendance::TYPE_OFFICE) {
            $nearest = null;
            $nearestDistance = INF;
            $matched = null;
            $matchedDistance = INF;

            foreach ($workingLocations as $candidate) {
                $candidateDistance = self::distanceInMeters(
                    $latitude,
                    $longitude,
                    (float) $candidate->latitude,
                    (float) $candidate->longitude
                );

                if ($candidateDistance < $nearestDistance) {
                    $nearest = $candidate;
                    $nearestDistance = $candidateDistance;
                }

                if ($candidateDistance <= (int) $candidate->radius_m && $candidateDistance < $matchedDistance) {
                    $matched = $candidate;
                    $matchedDistance = $candidateDistance;
                }
            }

            if (! $matched || ! $nearest) {
                throw new CheckInFailed(sprintf(
                    'Absen ditolak: %s m dari titik kantor terdekat, maksimal %s m.',
                    number_format($nearestDistance, 0, ',', '.'),
                    number_format((int) $nearest->radius_m, 0, ',', '.')
                ));
            }

            $location = $matched;
            $distance = $matchedDistance;
        } else {
            // Dinas luar: tanpa batas radius, cukup catat kantor terdekat untuk laporan.
            foreach ($workingLocations as $candidate) {
                $candidateDistance = self::distanceInMeters(
                    $latitude,
                    $longitude,
                    (float) $candidate->latitude,
                    (float) $candidate->longitude
                );

                if ($distance === null || $candidateDistance < $distance) {
                    $location = $candidate;
                    $distance = $candidateDistance;
                }
            }
        }

        $workStart = self::nearestWorkStart($location, $at, $employee);

        return Attendance::create([
            'employee_id' => $employee->id,
            'office_location_id' => $location?->id,
            'date' => $date,
            'check_in_time' => $at->format('H:i:s'),
            'status' => $at->format('H:i') > $workStart ? 'late' : 'present',
            'attendance_type' => $type,
            'latitude' => $latitude,
            'longitude' => $longitude,
            'distance_m' => $distance === null ? 0 : (int) round($distance),
            'field_note' => $fieldNote,
            'source' => $source,
        ]);
    }

    public static function distanceInMeters(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);

        $a = sin($dLat / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

        return 2 * 6371000 * asin(min(1, sqrt($a)));
    }
}
```

## `app/Services/AttendanceRecapService.php`

```php
<?php

namespace App\Services;

use App\Models\Attendance;
use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\OfficeLocation;
use App\Support\WorkingDayCalculator;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;

class AttendanceRecapService
{
    private const MONTHS = [
        1 => 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];

    private const DAILY_ALLOWANCE = 5000;

    private const OFFICE_ORDER = [
        'KANTOR PUSAT',
        'KANTOR SENORI',
        'KANTOR RENGEL',
        'KANTOR PRAMBON TERGAYANG',
    ];

    /** Nama kantor di database yang dipetakan ke urutan baku laporan. */
    private const OFFICE_ALIASES = [
        'PUSAT' => 'KANTOR PUSAT',
        'SENORI' => 'KANTOR SENORI',
        'RENGEL' => 'KANTOR RENGEL',
        'KANTOR TOMERTO' => 'KANTOR RENGEL',
        'TOMERTO' => 'KANTOR RENGEL',
        'PRAMBON' => 'KANTOR PRAMBON TERGAYANG',
        'PRAMBON TERGAYANG' => 'KANTOR PRAMBON TERGAYANG',
        'KANTOR PRAMBON' => 'KANTOR PRAMBON TERGAYANG',
    ];

    /** Urutan baku nama santri per kantor (bukan urutan abjad). */
    private const NAME_ORDER = [
        'KANTOR PUSAT' => [
            'Sudiono', 'Sutikno', 'Nurul Chasanah', 'Puji Astutik', 'Sumiyati',
            "Umi Masmu'ah", 'Genduk Suryawati', 'Abdur Rohman', 'Nisa Fitrianingwarih',
            'Arum Puspa Maharani', 'Nuraeni', 'Novita Nuraini', 'Bibik Narsih',
            'Nur Apianti', 'Dewi Suwatiningsih', 'Ina Sholihah', 'Anista Dewi Fitriana',
            'Deni Saputra', 'Moh. Khoirun Nafis', 'Isna Ainun Safitri',
        ],
        'KANTOR SENORI' => [
            'Afiyatin', 'Indah Ayu Lestari', 'Pina Febriana', 'Siti Qomariyah', 'Rusmiyatin',
        ],
        'KANTOR RENGEL' => [
            'Lusi Dwi Rahmawati', 'Fitriana', 'Muhammad Ahyar Rosyidi', 'Cinta Devi Nur Ramadhani',
        ],
        'KANTOR PRAMBON TERGAYANG' => [
            'Ririn Luriana', 'Rofi Andari Dwi Astutik', 'Sikka Ayu Prasetya', 'Ratna Della Romadhoni',
        ],
    ];

    /** Variasi ejaan di database yang disamakan dengan daftar baku. */
    private const NAME_ALIASES = [
        'NURAINI' => 'NURAENI',
        'NURAPIANTI' => 'NUR APIANTI',
        'ANISTA DWI FITRIANA' => 'ANISTA DEWI FITRIANA',
        'PINA FEBRIYANA' => 'PINA FEBRIANA',
        'SITI QHOMARIYAH' => 'SITI QOMARIYAH',
        'RUSMIATIN' => 'RUSMIYATIN',
        'ROVI ANDARI DWI ASTUTIK' => 'ROFI ANDARI DWI ASTUTIK',
        'SIKKA AYU ROMADHONI' => 'SIKKA AYU PRASETYA',
    ];

    public static function periodOptions(): array
    {
        $dates = array_filter([
            Attendance::min('date'),
            LeaveRequest::min('start_date'),
        ]);

        $first = $dates === [] ? null : Carbon::parse(min($dates));
        $firstYear = $first?->year ?? now()->year;
        $firstMonth = $first?->month ?? 1;
        $today = now();

        $years = range($firstYear, max($firstYear, $today->year));
        $months = [];

        foreach ($years as $year) {
            $from = $year === $firstYear ? $firstMonth : 1;
            $to = $year === $today->year ? max($from, $today->month) : 12;

            $months[$year] = range($from, $to);
        }

        return [
            'recapYears' => $years,
            'recapMonths' => $months,
            'recapMonthNames' => array_values(self::MONTHS),
        ];
    }

    public function build(?string $month, ?int $locationId): array
    {
        $month = $month ?: now()->format('Y-m');
        $start = Carbon::createFromFormat('Y-m-d', $month.'-01')->startOfMonth();
        $end = $start->copy()->endOfMonth();

        $today = Carbon::today();
        $cutoffLabel = null;

        if ($start->gt($today)) {
            $end = $start->copy()->subDay();
            $cutoffLabel = 'belum berjalan';
        } elseif ($end->gt($today)) {
            $end = $today->copy();
            $cutoffLabel = 's.d. '.$today->format('d/m/Y');
        }

        $office = $locationId ? OfficeLocation::find($locationId) : null;

        $employees = Employee::query()
            ->where('is_active', true)
            ->with('officeLocations')
            ->when($locationId, function ($query) use ($locationId) {
                $query->where(function ($query) use ($locationId) {
                    $query->where('office_location_id', $locationId)
                        ->orWhereHas('officeLocations', fn ($query) => $query->where('office_locations.id', $locationId));
                });
            })
            ->orderBy('name')
            ->get();

        $employeeIds = $employees->pluck('id');

        $attendances = Attendance::query()
            ->whereBetween('date', [$start->toDateString(), $end->toDateString()])
            ->whereIn('employee_id', $employeeIds)
            ->get()
            ->groupBy('employee_id');

        $leaves = LeaveRequest::with('leaveType')
            ->where('status', 'approved')
            ->whereIn('employee_id', $employeeIds)
            ->where('start_date', '<=', $end->toDateString())
            ->where('end_date', '>=', $start->toDateString())
            ->get()
            ->groupBy('employee_id');

        $groups = $this->sortGroups($office
            ? [['label' => $office->name, 'office' => $office, 'members' => $employees]]
            : $this->groupByOffice($employees));

        $groupedRows = [];

        foreach ($groups as $group) {
            $groupWorkDays = AttendanceService::workDays($group['office']);
            $periodWorkDays = WorkingDayCalculator::count($start, $end, $groupWorkDays);
            $rows = [];

            foreach ($group['members']->values() as $index => $employee) {
                $from = $start->copy();
                if ($employee->join_date && $employee->join_date->gt($from)) {
                    $from = $employee->join_date->copy();
                }

                $workDays = $from->gt($end) ? 0 : WorkingDayCalculator::count($from, $end, $groupWorkDays);

                $records = $attendances->get($employee->id, collect());
                $present = $records->where('status', 'present')->count();
                $late = $records->where('status', 'late')->count();
                $absent = max(0, $workDays - $present - $late);

                $leaveDays = 0;
                $leaveDetails = [];

                foreach ($leaves->get($employee->id, collect()) as $leave) {
                    $days = WorkingDayCalculator::count(
                        $leave->start_date->max($from),
                        $leave->end_date->min($end),
                        $groupWorkDays
                    );

                    if ($days > 0) {
                        $name = $leave->leaveType?->name ?? 'Izin';
                        $leaveDetails[$name] = ($leaveDetails[$name] ?? 0) + $days;
                        $leaveDays += $days;
                    }
                }

                $notes = [];
                foreach ($leaveDetails as $name => $days) {
                    $notes[] = $name.' '.$days.' hari';
                }

                $unexplained = max(0, $absent - $leaveDays);
                if ($unexplained > 0) {
                    $notes[] = 'tanpa keterangan '.$unexplained.' hari';
                }

                if ($absent === 0) {
                    $note = '—';
                } else {
                    $note = $notes === [] ? 'tanpa keterangan '.$absent.' hari' : implode(', ', $notes);
                }

                // Uang kehadiran hanya dihitung dari absen tepat waktu.
                $allowance = $present * self::DAILY_ALLOWANCE;

                $rows[] = [
                    'no' => $index + 1,
                    'name' => $employee->name,
                    'present' => $present,
                    'late' => $late,
                    'absent' => $absent,
                    'uang_perhari' => $allowance,
                    'uangPerHari' => $allowance,
                    'allowance' => $allowance,
                    'daily_allowance' => $allowance,
                    'money' => $allowance,
                    'total_allowance' => $allowance,
                    'note' => $note,
                ];
            }

            $groupedRows[] = [
                'label' => $group['label'],
                'workDays' => $periodWorkDays,
                'rows' => $rows,
            ];
        }

        return [
            'month' => $month,
            'periodLabel' => self::MONTHS[(int) $start->month].' '.$start->year,
            'endDateLabel' => strtoupper($end->day.' '.self::MONTHS[(int) $end->month].' '.$end->year),
            'officeLabel' => $office?->name ?? 'Semua lokasi kantor',
            'locationId' => $locationId,
            'cutoffLabel' => $cutoffLabel,
            'groups' => $groupedRows,
            'generatedAt' => now()->format('d/m/Y H:i'),
        ];
    }

    private function sortGroups(array $groups): array
    {
        foreach ($groups as &$group) {
            $label = self::canonicalOffice($group['label']);

            $group['label'] = $label;
            $group['members'] = $this->sortMembers($group['members'], self::NAME_ORDER[$label] ?? []);
        }
        unset($group);

        usort($groups, function (array $a, array $b): int {
            $rankA = self::officeRank($a['label']);
            $rankB = self::officeRank($b['label']);

            return ($rankA <=> $rankB) ?: strcasecmp($a['label'], $b['label']);
        });

        return $groups;
    }

    public static function canonicalOffice(string $label): string
    {
        $key = preg_replace('/\s+/', ' ', strtoupper(trim($label))) ?? '';

        return self::OFFICE_ALIASES[$key] ?? $key;
    }

    public static function officeRank(string $label): int
    {
        $index = array_search($label, self::OFFICE_ORDER, true);

        return $index === false ? count(self::OFFICE_ORDER) : $index;
    }

    private function sortMembers(Collection $members, array $order): Collection
    {
        $ranks = [];

        foreach ($order as $index => $name) {
            $ranks[self::normalizeName($name)] = $index;
        }

        return $members->sort(function ($a, $b) use ($ranks): int {
            $rankA = $ranks[self::normalizeName($a->name)] ?? PHP_INT_MAX;
            $rankB = $ranks[self::normalizeName($b->name)] ?? PHP_INT_MAX;

            return ($rankA <=> $rankB) ?: strcasecmp($a->name, $b->name);
        })->values();
    }

    public static function normalizeName(string $name): string
    {
        $upper = preg_replace('/\s+/', ' ', strtoupper(trim($name))) ?? '';
        $upper = self::NAME_ALIASES[$upper] ?? $upper;

        return preg_replace('/[^A-Z0-9]/', '', $upper) ?? '';
    }

    /** Peringkat nama santri dalam satu kantor, mengikuti urutan baku rekap. */
    public static function nameRank(string $name, string $officeLabel): int
    {
        $ranks = [];

        foreach (self::NAME_ORDER[self::canonicalOffice($officeLabel)] ?? [] as $index => $canonical) {
            $ranks[self::normalizeName($canonical)] = $index;
        }

        return $ranks[self::normalizeName($name)] ?? PHP_INT_MAX;
    }

    private function groupByOffice(Collection $employees): array
    {
        $groups = [];

        foreach (OfficeLocation::orderBy('id')->get() as $office) {
            $members = $employees->filter(function ($employee) use ($office) {
                $primaryId = $employee->office_location_id ?? $employee->officeLocations->first()?->id;

                return (string) $primaryId === (string) $office->id;
            });

            if ($members->isNotEmpty()) {
                $groups[] = ['label' => $office->name, 'office' => $office, 'members' => $members];
            }
        }

        $withoutOffice = $employees->filter(
            fn ($employee) => $employee->office_location_id === null && $employee->officeLocations->isEmpty()
        );

        if ($withoutOffice->isNotEmpty()) {
            $groups[] = ['label' => 'Tanpa lokasi kantor', 'office' => null, 'members' => $withoutOffice];
        }

        return $groups;
    }
}
```

## `app/Support/WorkingDayCalculator.php`

```php
<?php

namespace App\Support;

use App\Models\Holiday;
use App\Models\Setting;
use Carbon\CarbonInterface;
use Illuminate\Support\Carbon;

class WorkingDayCalculator
{
    public static function count(CarbonInterface $start, CarbonInterface $end, ?array $workDays = null): int
    {
        $cursor = Carbon::parse($start->toDateString());
        $last = Carbon::parse($end->toDateString());

        if ($last->lt($cursor)) {
            return 0;
        }

        $workDays = array_map(
            'intval',
            $workDays ?? Setting::get('work_days', [1, 2, 3, 4, 5, 6])
        );

        $holidays = self::holidayDates($cursor, $last);
        $count = 0;

        while ($cursor->lte($last)) {
            $date = $cursor->toDateString();

            if (in_array($cursor->isoWeekday(), $workDays, true) && ! isset($holidays[$date])) {
                $count++;
            }

            $cursor->addDay();
        }

        return $count;
    }

    /**
     * @return array<string, true>
     */
    private static function holidayDates(CarbonInterface $start, CarbonInterface $end): array
    {
        $dates = [];

        $holidays = Holiday::query()
            ->where('start_date', '<=', $end->toDateString())
            ->where(function ($query) use ($start) {
                $query->whereNull('end_date')
                    ->orWhere('end_date', '>=', $start->toDateString());
            })
            ->get();

        $rangeStart = Carbon::parse($start->toDateString());
        $rangeEnd = Carbon::parse($end->toDateString());

        foreach ($holidays as $holiday) {
            $from = $holiday->start_date->copy();
            $to = ($holiday->end_date ?? $holiday->start_date)->copy();

            if ($from->lt($rangeStart)) {
                $from = $rangeStart->copy();
            }

            if ($to->gt($rangeEnd)) {
                $to = $rangeEnd->copy();
            }

            while ($from->lte($to)) {
                $dates[$from->toDateString()] = true;
                $from->addDay();
            }
        }

        return $dates;
    }
}
```

## `app/Support/RecapExporter.php`

```php
<?php

namespace App\Support;

use Barryvdh\DomPDF\Facade\Pdf;
use OpenSpout\Common\Entity\Cell;
use OpenSpout\Common\Entity\Row;
use OpenSpout\Common\Entity\Style\Border;
use OpenSpout\Common\Entity\Style\BorderPart;
use OpenSpout\Common\Entity\Style\CellAlignment;
use OpenSpout\Common\Entity\Style\CellVerticalAlignment;
use OpenSpout\Common\Entity\Style\Style;
use OpenSpout\Writer\XLSX\Entity\SheetView;
use OpenSpout\Writer\XLSX\Options;
use OpenSpout\Writer\XLSX\Options\HeaderFooter;
use OpenSpout\Writer\XLSX\Options\PageMargin;
use OpenSpout\Writer\XLSX\Options\PageOrientation;
use OpenSpout\Writer\XLSX\Options\PaperSize;
use OpenSpout\Writer\XLSX\Options\PageSetup;
use OpenSpout\Writer\XLSX\Writer;
use Symfony\Component\HttpFoundation\StreamedResponse;

class RecapExporter
{
    public function csv(array $report): StreamedResponse
    {
        $filename = 'rekap-absensi-'.$report['month'].'.csv';

        return response()->streamDownload(function () use ($report) {
            $out = fopen('php://output', 'w');

            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, ['REKAP ABSENSI BULANAN'], ';');
            fputcsv($out, [
                'Periode', $report['periodLabel'].($report['cutoffLabel'] ? ' ('.$report['cutoffLabel'].')' : ''),
            ], ';');

            foreach ($report['groups'] as $group) {
                fwrite($out, "\r\n");
                fputcsv($out, [$group['label']], ';');
                fputcsv($out, ['No', 'Nama Santri', 'Masuk Tepat Waktu', 'Masuk Terlambat', 'Tidak Masuk', 'Uang Perhari', 'Keterangan'], ';');

                foreach ($group['rows'] as $row) {
                    fputcsv($out, [
                        $row['no'], $row['name'], $row['present'], $row['late'], $row['absent'], $row['uang_perhari'], $row['note'],
                    ], ';');
                }
            }

            fclose($out);
        }, $filename, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function xlsx(array $report): void
    {
        $fontName = 'Times New Roman';

        $options = new Options();
        $options->DEFAULT_ROW_STYLE->setFontName($fontName)->setFontSize(11);
        $options->setColumnWidth(12, 1);
        $options->setColumnWidth(30, 2);
        $options->setColumnWidth(17, 3);
        $options->setColumnWidth(17, 4);
        $options->setColumnWidth(13, 5);
        $options->setColumnWidth(15, 6);
        $options->setColumnWidth(38, 7);
        $options->setPageSetup(new PageSetup(PageOrientation::PORTRAIT, PaperSize::A4, 0, 1));
        $options->setPageMargin(new PageMargin());
        // OpenSpout tidak meng-escape header/footer, jadi &P dan &N harus ditulis sebagai entitas XML.
        $options->setHeaderFooter(new HeaderFooter(null, 'Halaman &amp;P dari &amp;N'));

        $writer = new Writer($options);
        $writer->openToBrowser('rekap-absensi-'.$report['month'].'.xlsx');
        $writer->getCurrentSheet()
            ->setName('Rekap Absensi')
            ->setSheetView((new SheetView())->setShowGridLines(false));

        $border = new Border(
            new BorderPart(Border::LEFT, 'FF000000', Border::WIDTH_THIN),
            new BorderPart(Border::RIGHT, 'FF000000', Border::WIDTH_THIN),
            new BorderPart(Border::TOP, 'FF000000', Border::WIDTH_THIN),
            new BorderPart(Border::BOTTOM, 'FF000000', Border::WIDTH_THIN),
        );

        $titleStyle = (new Style())
            ->setFontName($fontName)
            ->setFontBold()
            ->setFontSize(14)
            ->setCellAlignment(CellAlignment::CENTER)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);
        $labelStyle = (new Style())
            ->setFontName($fontName)
            ->setFontBold()
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);
        $valueStyle = (new Style())
            ->setFontName($fontName)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);
        $headerStyle = (new Style())
            ->setFontName($fontName)
            ->setFontBold()
            ->setBackgroundColor('FF7AC143')
            ->setCellAlignment(CellAlignment::CENTER)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setShouldWrapText()
            ->setBorder($border);
        $nameStyle = (new Style())
            ->setFontName($fontName)
            ->setFontBold()
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);
        $centerStyle = (new Style())
            ->setFontName($fontName)
            ->setCellAlignment(CellAlignment::CENTER)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);
        $noteStyle = (new Style())
            ->setFontName($fontName)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setShouldWrapText()
            ->setBorder($border);
        $officeStyle = (new Style())
            ->setFontName($fontName)
            ->setFontBold()
            ->setFontSize(12)
            ->setCellAlignment(CellAlignment::CENTER)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER);
        $footerStyle = (new Style())
            ->setFontName($fontName)
            ->setFontSize(9)
            ->setFontColor('6B7280')
            ->setCellAlignment(CellAlignment::RIGHT)
            ->setCellVerticalAlignment(CellVerticalAlignment::CENTER)
            ->setBorder($border);

        $row = 1;

        $options->mergeCells(0, $row, 6, $row);
        $writer->addRow((new Row([
            Cell::fromValue('REKAP ABSENSI BULANAN', $titleStyle),
            Cell::fromValue(null, $titleStyle),
            Cell::fromValue(null, $titleStyle),
            Cell::fromValue(null, $titleStyle),
            Cell::fromValue(null, $titleStyle),
            Cell::fromValue(null, $titleStyle),
            Cell::fromValue(null, $titleStyle),
        ]))->setHeight(28));
        $row++;

        $periodText = $report['periodLabel'].($report['cutoffLabel'] ? ' ('.$report['cutoffLabel'].')' : '');

        $options->mergeCells(1, $row, 6, $row);
        $writer->addRow((new Row([
            Cell::fromValue('Periode', $labelStyle),
            Cell::fromValue($periodText, $valueStyle),
            Cell::fromValue(null, $valueStyle),
            Cell::fromValue(null, $valueStyle),
            Cell::fromValue(null, $valueStyle),
            Cell::fromValue(null, $valueStyle),
            Cell::fromValue(null, $valueStyle),
        ]))->setHeight(18));
        $row++;

        $writer->addRow((new Row([Cell::fromValue(null)]))->setHeight(8));
        $row++;

        foreach ($report['groups'] as $group) {
            $options->mergeCells(0, $row, 6, $row);
            $writer->addRow((new Row([
                Cell::fromValue($group['label'], $officeStyle),
                Cell::fromValue(null, $officeStyle),
                Cell::fromValue(null, $officeStyle),
                Cell::fromValue(null, $officeStyle),
                Cell::fromValue(null, $officeStyle),
                Cell::fromValue(null, $officeStyle),
                Cell::fromValue(null, $officeStyle),
            ]))->setHeight(22));
            $row++;

            $options->mergeCells(0, $row, 0, $row + 1);
            $options->mergeCells(1, $row, 1, $row + 1);
            $options->mergeCells(2, $row, 3, $row);
            $options->mergeCells(4, $row, 4, $row + 1);
            $options->mergeCells(5, $row, 5, $row + 1);
            $options->mergeCells(6, $row, 6, $row + 1);

            $writer->addRow((new Row([
                Cell::fromValue('No', $headerStyle),
                Cell::fromValue('Nama Santri', $headerStyle),
                Cell::fromValue('Masuk', $headerStyle),
                Cell::fromValue(null, $headerStyle),
                Cell::fromValue('Tidak Masuk', $headerStyle),
                Cell::fromValue('Uang Perhari', $headerStyle),
                Cell::fromValue('Keterangan', $headerStyle),
            ]))->setHeight(20));

            $writer->addRow((new Row([
                Cell::fromValue(null, $headerStyle),
                Cell::fromValue(null, $headerStyle),
                Cell::fromValue('Tepat Waktu', $headerStyle),
                Cell::fromValue('Terlambat', $headerStyle),
                Cell::fromValue(null, $headerStyle),
                Cell::fromValue(null, $headerStyle),
                Cell::fromValue(null, $headerStyle),
            ]))->setHeight(22));
            $row += 2;

            foreach ($group['rows'] as $data) {
                $writer->addRow((new Row([
                    Cell::fromValue($data['no'], $centerStyle),
                    Cell::fromValue($data['name'], $nameStyle),
                    Cell::fromValue($data['present'], $centerStyle),
                    Cell::fromValue($data['late'], $centerStyle),
                    Cell::fromValue($data['absent'], $centerStyle),
                    Cell::fromValue($data['uang_perhari'], $centerStyle),
                    Cell::fromValue($data['note'], $noteStyle),
                ]))->setHeight(20));
                $row++;
            }

            $writer->addRow((new Row([Cell::fromValue(null)]))->setHeight(8));
            $row++;
        }

        $options->mergeCells(0, $row, 6, $row);
        $writer->addRow(new Row([
            Cell::fromValue('Dicetak '.$report['generatedAt'].' WIB · BMT Cinde Barokah', $footerStyle),
            Cell::fromValue(null, $footerStyle),
            Cell::fromValue(null, $footerStyle),
            Cell::fromValue(null, $footerStyle),
            Cell::fromValue(null, $footerStyle),
            Cell::fromValue(null, $footerStyle),
            Cell::fromValue(null, $footerStyle),
        ]));

        $writer->close();
    }

    public function pdf(array $report)
    {
        $pdf = Pdf::loadView('attendances.recap-pdf', $report)
            ->setPaper('a4', 'portrait');

        return $pdf->download('rekap-absensi-'.$report['month'].'.pdf');
    }
}
```

## `config/app.php`

```php
<?php

use Illuminate\Support\Facades\Facade;

return [

    /*
    |--------------------------------------------------------------------------
    | Application Name
    |--------------------------------------------------------------------------
    |
    | This value is the name of your application. This value is used when the
    | framework needs to place the application's name in a notification or
    | any other location as required by the application or its packages.
    |
    */

    'name' => env('APP_NAME', 'Laravel'),

    /*
    |--------------------------------------------------------------------------
    | Application Environment
    |--------------------------------------------------------------------------
    |
    | This value determines the "environment" your application is currently
    | running in. This may determine how you prefer to configure various
    | services the application utilizes. Set this in your ".env" file.
    |
    */

    'env' => env('APP_ENV', 'production'),

    /*
    |--------------------------------------------------------------------------
    | Application Debug Mode
    |--------------------------------------------------------------------------
    |
    | When your application is in debug mode, detailed error messages with
    | stack traces will be shown on every error that occurs within your
    | application. If disabled, a simple generic error page is shown.
    |
    */

    'debug' => (bool) env('APP_DEBUG', false),

    /*
    |--------------------------------------------------------------------------
    | Application URL
    |--------------------------------------------------------------------------
    |
    | This URL is used by the console to properly generate URLs when using
    | the Artisan command line tool. You should set this to the root of
    | your application so that it is used when running Artisan tasks.
    |
    */

    'url' => env('APP_URL', 'http://localhost'),

    'asset_url' => env('ASSET_URL', '/'),

    /*
    |--------------------------------------------------------------------------
    | Application Timezone
    |--------------------------------------------------------------------------
    |
    | Here you may specify the default timezone for your application, which
    | will be used by the PHP date and date-time functions. We have gone
    | ahead and set this to a sensible default for you out of the box.
    |
    */

    'timezone' => 'Asia/Jakarta',

    /*
    |--------------------------------------------------------------------------
    | Application Locale Configuration
    |--------------------------------------------------------------------------
    |
    | The application locale determines the default locale that will be used
    | by the translation service provider. You are free to set this value
    | to any of the locales which will be supported by the application.
    |
    */

    'locale' => 'en',

    /*
    |--------------------------------------------------------------------------
    | Application Fallback Locale
    |--------------------------------------------------------------------------
    |
    | The fallback locale determines the locale to use when the current one
    | is not available. You may change the value to correspond to any of
    | the language folders that are provided through your application.
    |
    */

    'fallback_locale' => 'en',

    /*
    |--------------------------------------------------------------------------
    | Faker Locale
    |--------------------------------------------------------------------------
    |
    | This locale will be used by the Faker PHP library when generating fake
    | data for your database seeds. For example, this will be used to get
    | localized telephone numbers, street address information and more.
    |
    */

    'faker_locale' => 'en_US',

    /*
    |--------------------------------------------------------------------------
    | Encryption Key
    |--------------------------------------------------------------------------
    |
    | This key is used by the Illuminate encrypter service and should be set
    | to a random, 32 character string, otherwise these encrypted strings
    | will not be safe. Please do this before deploying an application!
    |
    */

    'key' => env('APP_KEY'),

    'cipher' => 'AES-256-CBC',

    /*
    |--------------------------------------------------------------------------
    | Maintenance Mode Driver
    |--------------------------------------------------------------------------
    |
    | These configuration options determine the driver used to determine and
    | manage Laravel's "maintenance mode" status. The "cache" driver will
    | allow maintenance mode to be controlled across multiple machines.
    |
    | Supported drivers: "file", "cache"
    |
    */

    'maintenance' => [
        'driver' => 'file',
        // 'store'  => 'redis',
    ],

    /*
    |--------------------------------------------------------------------------
    | Autoloaded Service Providers
    |--------------------------------------------------------------------------
    |
    | The service providers listed here will be automatically loaded on the
    | request to your application. Feel free to add your own services to
    | this array to grant expanded functionality to your applications.
    |
    */

    'providers' => [

        /*
         * Laravel Framework Service Providers...
         */
        Illuminate\Auth\AuthServiceProvider::class,
        Illuminate\Broadcasting\BroadcastServiceProvider::class,
        Illuminate\Bus\BusServiceProvider::class,
        Illuminate\Cache\CacheServiceProvider::class,
        Illuminate\Foundation\Providers\ConsoleSupportServiceProvider::class,
        Illuminate\Cookie\CookieServiceProvider::class,
        Illuminate\Database\DatabaseServiceProvider::class,
        Illuminate\Encryption\EncryptionServiceProvider::class,
        Illuminate\Filesystem\FilesystemServiceProvider::class,
        Illuminate\Foundation\Providers\FoundationServiceProvider::class,
        Illuminate\Hashing\HashServiceProvider::class,
        Illuminate\Mail\MailServiceProvider::class,
        Illuminate\Notifications\NotificationServiceProvider::class,
        Illuminate\Pagination\PaginationServiceProvider::class,
        Illuminate\Pipeline\PipelineServiceProvider::class,
        Illuminate\Queue\QueueServiceProvider::class,
        Illuminate\Redis\RedisServiceProvider::class,
        Illuminate\Auth\Passwords\PasswordResetServiceProvider::class,
        Illuminate\Session\SessionServiceProvider::class,
        Illuminate\Translation\TranslationServiceProvider::class,
        Illuminate\Validation\ValidationServiceProvider::class,
        Illuminate\View\ViewServiceProvider::class,

        /*
         * Package Service Providers...
         */

        /*
         * Application Service Providers...
         */
        App\Providers\AppServiceProvider::class,
        App\Providers\AuthServiceProvider::class,
        // App\Providers\BroadcastServiceProvider::class,
        App\Providers\EventServiceProvider::class,
        App\Providers\RouteServiceProvider::class,

    ],

    /*
    |--------------------------------------------------------------------------
    | Class Aliases
    |--------------------------------------------------------------------------
    |
    | This array of class aliases will be registered when this application
    | is started. However, feel free to register as many as you wish as
    | the aliases are "lazy" loaded so they don't hinder performance.
    |
    */

    'aliases' => Facade::defaultAliases()->merge([
        // 'ExampleClass' => App\Example\ExampleClass::class,
    ])->toArray(),

];
```

## `config/auth.php`

```php
<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Authentication Defaults
    |--------------------------------------------------------------------------
    |
    | This option controls the default authentication "guard" and password
    | reset options for your application. You may change these defaults
    | as required, but they're a perfect start for most applications.
    |
    */

    'defaults' => [
        'guard' => 'web',
        'passwords' => 'users',
    ],

    /*
    |--------------------------------------------------------------------------
    | Authentication Guards
    |--------------------------------------------------------------------------
    |
    | Next, you may define every authentication guard for your application.
    | Of course, a great default configuration has been defined for you
    | here which uses session storage and the Eloquent user provider.
    |
    | All authentication drivers have a user provider. This defines how the
    | users are actually retrieved out of your database or other storage
    | mechanisms used by this application to persist your user's data.
    |
    | Supported: "session"
    |
    */

    'guards' => [
        'web' => [
            'driver' => 'session',
            'provider' => 'users',
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | User Providers
    |--------------------------------------------------------------------------
    |
    | All authentication drivers have a user provider. This defines how the
    | users are actually retrieved out of your database or other storage
    | mechanisms used by this application to persist your user's data.
    |
    | If you have multiple user tables or models you may configure multiple
    | sources which represent each model / table. These sources may then
    | be assigned to any extra authentication guards you have defined.
    |
    | Supported: "database", "eloquent"
    |
    */

    'providers' => [
        'users' => [
            'driver' => 'eloquent',
            'model' => App\Models\User::class,
        ],

        // 'users' => [
        //     'driver' => 'database',
        //     'table' => 'users',
        // ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Resetting Passwords
    |--------------------------------------------------------------------------
    |
    | You may specify multiple password reset configurations if you have more
    | than one user table or model in the application and you want to have
    | separate password reset settings based on the specific user types.
    |
    | The expire time is the number of minutes that each reset token will be
    | considered valid. This security feature keeps tokens short-lived so
    | they have less time to be guessed. You may change this as needed.
    |
    | The throttle setting is the number of seconds a user must wait before
    | generating more password reset tokens. This prevents the user from
    | quickly generating a very large amount of password reset tokens.
    |
    */

    'passwords' => [
        'users' => [
            'provider' => 'users',
            'table' => 'password_reset_tokens',
            'expire' => 60,
            'throttle' => 60,
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Password Confirmation Timeout
    |--------------------------------------------------------------------------
    |
    | Here you may define the amount of seconds before a password confirmation
    | times out and the user is prompted to re-enter their password via the
    | confirmation screen. By default, the timeout lasts for three hours.
    |
    */

    'password_timeout' => 10800,

];
```

## `config/cors.php`

```php
<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Cross-Origin Resource Sharing (CORS) Configuration
    |--------------------------------------------------------------------------
    |
    | Here you may configure your settings for cross-origin resource sharing
    | or "CORS". This determines what cross-origin operations may execute
    | in web browsers. You are free to adjust these settings as needed.
    |
    | To learn more: https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS
    |
    */

    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'],

    'allowed_origins' => array_values(array_filter(array_map('trim', explode(',', (string) env('CORS_ALLOWED_ORIGINS', ''))))),

    'allowed_origins_patterns' => [
        '#^https?://localhost(:\d+)?$#',
        '#^https?://127\.0\.0\.1(:\d+)?$#',
    ],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => false,

];
```

## `config/database.php`

```php
<?php

use Illuminate\Support\Str;

return [

    /*
    |--------------------------------------------------------------------------
    | Default Database Connection Name
    |--------------------------------------------------------------------------
    |
    | Here you may specify which of the database connections below you wish
    | to use as your default connection for all database work. Of course
    | you may use many connections at once using the Database library.
    |
    */

    'default' => env('DB_CONNECTION', 'mysql'),

    /*
    |--------------------------------------------------------------------------
    | Database Connections
    |--------------------------------------------------------------------------
    |
    | Here are each of the database connections setup for your application.
    | Of course, examples of configuring each database platform that is
    | supported by Laravel is shown below to make development simple.
    |
    |
    | All database work in Laravel is done through the PHP PDO facilities
    | so make sure you have the driver for your particular database of
    | choice installed on your machine before you begin development.
    |
    */

    'connections' => [

        'sqlite' => [
            'driver' => 'sqlite',
            'url' => env('DATABASE_URL'),
            'database' => env('DB_DATABASE', database_path('database.sqlite')),
            'prefix' => '',
            'foreign_key_constraints' => env('DB_FOREIGN_KEYS', true),
        ],

        'mysql' => [
            'driver' => 'mysql',
            'url' => env('DATABASE_URL'),
            'host' => env('DB_HOST', '127.0.0.1'),
            'port' => env('DB_PORT', '3306'),
            'database' => env('DB_DATABASE', 'forge'),
            'username' => env('DB_USERNAME', 'forge'),
            'password' => env('DB_PASSWORD', ''),
            'unix_socket' => env('DB_SOCKET', ''),
            'charset' => 'utf8mb4',
            'collation' => 'utf8mb4_unicode_ci',
            'prefix' => '',
            'prefix_indexes' => true,
            'strict' => true,
            'engine' => null,
            'options' => extension_loaded('pdo_mysql') ? array_filter([
                PDO::MYSQL_ATTR_SSL_CA => env('MYSQL_ATTR_SSL_CA'),
            ]) : [],
        ],

        'pgsql' => [
            'driver' => 'pgsql',
            'url' => env('DATABASE_URL'),
            'host' => env('DB_HOST', '127.0.0.1'),
            'port' => env('DB_PORT', '5432'),
            'database' => env('DB_DATABASE', 'forge'),
            'username' => env('DB_USERNAME', 'forge'),
            'password' => env('DB_PASSWORD', ''),
            'charset' => 'utf8',
            'prefix' => '',
            'prefix_indexes' => true,
            'search_path' => 'public',
            'sslmode' => 'prefer',
        ],

        'sqlsrv' => [
            'driver' => 'sqlsrv',
            'url' => env('DATABASE_URL'),
            'host' => env('DB_HOST', 'localhost'),
            'port' => env('DB_PORT', '1433'),
            'database' => env('DB_DATABASE', 'forge'),
            'username' => env('DB_USERNAME', 'forge'),
            'password' => env('DB_PASSWORD', ''),
            'charset' => 'utf8',
            'prefix' => '',
            'prefix_indexes' => true,
            // 'encrypt' => env('DB_ENCRYPT', 'yes'),
            // 'trust_server_certificate' => env('DB_TRUST_SERVER_CERTIFICATE', 'false'),
        ],

    ],

    /*
    |--------------------------------------------------------------------------
    | Migration Repository Table
    |--------------------------------------------------------------------------
    |
    | This table keeps track of all the migrations that have already run for
    | your application. Using this information, we can determine which of
    | the migrations on disk haven't actually been run in the database.
    |
    */

    'migrations' => 'migrations',

    /*
    |--------------------------------------------------------------------------
    | Redis Databases
    |--------------------------------------------------------------------------
    |
    | Redis is an open source, fast, and advanced key-value store that also
    | provides a richer body of commands than a typical key-value system
    | such as APC or Memcached. Laravel makes it easy to dig right in.
    |
    */

    'redis' => [

        'client' => env('REDIS_CLIENT', 'phpredis'),

        'options' => [
            'cluster' => env('REDIS_CLUSTER', 'redis'),
            'prefix' => env('REDIS_PREFIX', Str::slug(env('APP_NAME', 'laravel'), '_').'_database_'),
        ],

        'default' => [
            'url' => env('REDIS_URL'),
            'host' => env('REDIS_HOST', '127.0.0.1'),
            'username' => env('REDIS_USERNAME'),
            'password' => env('REDIS_PASSWORD'),
            'port' => env('REDIS_PORT', '6379'),
            'database' => env('REDIS_DB', '0'),
        ],

        'cache' => [
            'url' => env('REDIS_URL'),
            'host' => env('REDIS_HOST', '127.0.0.1'),
            'username' => env('REDIS_USERNAME'),
            'password' => env('REDIS_PASSWORD'),
            'port' => env('REDIS_PORT', '6379'),
            'database' => env('REDIS_CACHE_DB', '1'),
        ],

    ],

];
```

## `config/filesystems.php`

```php
<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Default Filesystem Disk
    |--------------------------------------------------------------------------
    |
    | Here you may specify the default filesystem disk that should be used
    | by the framework. The "local" disk, as well as a variety of cloud
    | based disks are available to your application. Just store away!
    |
    */

    'default' => env('FILESYSTEM_DISK', 'local'),

    /*
    |--------------------------------------------------------------------------
    | Filesystem Disks
    |--------------------------------------------------------------------------
    |
    | Here you may configure as many filesystem "disks" as you wish, and you
    | may even configure multiple disks of the same driver. Defaults have
    | been set up for each driver as an example of the required values.
    |
    | Supported Drivers: "local", "ftp", "sftp", "s3"
    |
    */

    'disks' => [

        'local' => [
            'driver' => 'local',
            'root' => storage_path('app'),
            'throw' => false,
        ],

        'public' => [
            'driver' => 'local',
            'root' => storage_path('app/public'),
            'url' => env('APP_URL').'/storage',
            'visibility' => 'public',
            'throw' => false,
        ],

        's3' => [
            'driver' => 's3',
            'key' => env('AWS_ACCESS_KEY_ID'),
            'secret' => env('AWS_SECRET_ACCESS_KEY'),
            'region' => env('AWS_DEFAULT_REGION'),
            'bucket' => env('AWS_BUCKET'),
            'url' => env('AWS_URL'),
            'endpoint' => env('AWS_ENDPOINT'),
            'use_path_style_endpoint' => env('AWS_USE_PATH_STYLE_ENDPOINT', false),
            'throw' => false,
        ],

    ],

    /*
    |--------------------------------------------------------------------------
    | Symbolic Links
    |--------------------------------------------------------------------------
    |
    | Here you may configure the symbolic links that will be created when the
    | `storage:link` Artisan command is executed. The array keys should be
    | the locations of the links and the values should be their targets.
    |
    */

    'links' => [
        public_path('storage') => storage_path('app/public'),
    ],

];
```

## `config/sanctum.php`

```php
<?php

use Laravel\Sanctum\Sanctum;

return [

    /*
    |--------------------------------------------------------------------------
    | Stateful Domains
    |--------------------------------------------------------------------------
    |
    | Requests from the following domains / hosts will receive stateful API
    | authentication cookies. Typically, these should include your local
    | and production domains which access your API via a frontend SPA.
    |
    */

    'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', sprintf(
        '%s%s',
        'localhost,localhost:3000,127.0.0.1,127.0.0.1:8000,::1',
        Sanctum::currentApplicationUrlWithPort()
    ))),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Guards
    |--------------------------------------------------------------------------
    |
    | This array contains the authentication guards that will be checked when
    | Sanctum is trying to authenticate a request. If none of these guards
    | are able to authenticate the request, Sanctum will use the bearer
    | token that's present on an incoming request for authentication.
    |
    */

    'guard' => ['web'],

    /*
    |--------------------------------------------------------------------------
    | Expiration Minutes
    |--------------------------------------------------------------------------
    |
    | This value controls the number of minutes until an issued token will be
    | considered expired. If this value is null, personal access tokens do
    | not expire. This won't tweak the lifetime of first-party sessions.
    |
    */

    'expiration' => (int) env('SANCTUM_EXPIRATION', 43200),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Middleware
    |--------------------------------------------------------------------------
    |
    | When authenticating your first-party SPA with Sanctum you may need to
    | customize some of the middleware Sanctum uses while processing the
    | request. You may change the middleware listed below as required.
    |
    */

    'middleware' => [
        'verify_csrf_token' => App\Http\Middleware\VerifyCsrfToken::class,
        'encrypt_cookies' => App\Http\Middleware\EncryptCookies::class,
    ],

];
```

## `database/seeders/DatabaseSeeder.php`

```php
<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@absensibmt.test'],
            [
                'name' => 'John Doe',
                'username' => 'johndoe',
                'role' => 'admin',
                'password' => Hash::make('password'),
            ]
        );
    }
}
```

## Migrations (database/migrations)

Urutan migration dari yang paling lama ke paling baru.

### `database/migrations/2014_10_12_000000_create_users_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('username')->nullable()->unique();
            $table->string('email')->unique();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('password');
            $table->rememberToken();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('users');
    }
};
```

### `database/migrations/2014_10_12_100000_create_password_reset_tokens_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('password_reset_tokens');
    }
};
```

### `database/migrations/2019_08_19_000000_create_failed_jobs_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('failed_jobs', function (Blueprint $table) {
            $table->id();
            $table->string('uuid')->unique();
            $table->text('connection');
            $table->text('queue');
            $table->longText('payload');
            $table->longText('exception');
            $table->timestamp('failed_at')->useCurrent();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('failed_jobs');
    }
};
```

### `database/migrations/2019_12_14_000001_create_personal_access_tokens_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('personal_access_tokens', function (Blueprint $table) {
            $table->id();
            $table->morphs('tokenable');
            $table->string('name');
            $table->string('token', 64)->unique();
            $table->text('abilities')->nullable();
            $table->timestamp('last_used_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('personal_access_tokens');
    }
};
```

### `database/migrations/2026_11_04_000001_create_office_locations_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('office_locations', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('code', 50)->unique();
            $table->string('address', 500);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->unsignedInteger('radius_m')->default(150);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('office_locations');
    }
};
```

### `database/migrations/2026_11_04_000002_create_departments_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('departments', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('code', 50)->unique();
            $table->string('description', 500)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('departments');
    }
};
```

### `database/migrations/2026_11_04_000003_rename_departments_to_divisions.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::rename('departments', 'divisions');
    }

    public function down(): void
    {
        Schema::rename('divisions', 'departments');
    }
};
```

### `database/migrations/2026_11_04_000004_create_employees_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employees', function (Blueprint $table) {
            $table->id();
            $table->string('nik', 30)->unique();
            $table->string('name', 100);
            $table->string('position', 100)->nullable();
            $table->foreignId('division_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('office_location_id')->nullable()->constrained()->nullOnDelete();
            $table->string('phone', 20)->nullable();
            $table->date('join_date')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('employees');
    }
};
```

### `database/migrations/2026_11_04_000005_create_positions_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('positions', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('code', 50)->unique();
            $table->string('description', 500)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('positions');
    }
};
```

### `database/migrations/2026_11_04_000006_add_position_id_to_employees.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->foreignId('position_id')->nullable()->after('name')->constrained()->nullOnDelete();
            $table->dropColumn('position');
        });
    }

    public function down(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->string('position', 100)->nullable()->after('name');
            $table->dropConstrainedForeignId('position_id');
        });
    }
};
```

### `database/migrations/2026_11_04_000007_create_holidays_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('holidays', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->date('start_date');
            $table->date('end_date')->nullable();
            $table->string('type', 20);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('holidays');
    }
};
```

### `database/migrations/2026_11_04_000008_create_settings_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('settings', function (Blueprint $table) {
            $table->id();
            $table->string('key', 100)->unique();
            $table->text('value')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('settings');
    }
};
```

### `database/migrations/2026_11_04_000009_create_leave_types_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('leave_types', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('code', 50)->unique();
            $table->string('description', 500)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('leave_types');
    }
};
```

### `database/migrations/2026_11_04_000010_create_leave_requests_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('leave_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('employee_id')->constrained()->cascadeOnDelete();
            $table->foreignId('leave_type_id')->constrained()->cascadeOnDelete();
            $table->date('start_date');
            $table->date('end_date');
            $table->text('note')->nullable();
            $table->string('status', 20)->default('pending');
            $table->foreignId('verified_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('verified_at')->nullable();
            $table->string('rejection_reason', 500)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('leave_requests');
    }
};
```

### `database/migrations/2026_11_04_000011_drop_code_from_office_locations_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->dropUnique(['code']);
        });

        Schema::table('office_locations', function (Blueprint $table) {
            $table->dropColumn('code');
        });
    }

    public function down(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->string('code', 50)->nullable()->unique()->after('name');
        });
    }
};
```

### `database/migrations/2026_11_04_000012_drop_code_from_master_tables.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $indexes = [
            'divisions' => 'departments_code_unique',
            'positions' => 'positions_code_unique',
            'leave_types' => 'leave_types_code_unique',
        ];

        foreach ($indexes as $tableName => $indexName) {
            Schema::table($tableName, function (Blueprint $table) use ($indexName) {
                $table->dropUnique($indexName);
            });

            Schema::table($tableName, function (Blueprint $table) {
                $table->dropColumn('code');
            });
        }
    }

    public function down(): void
    {
        foreach (['divisions', 'positions', 'leave_types'] as $tableName) {
            Schema::table($tableName, function (Blueprint $table) {
                $table->string('code', 50)->nullable()->unique()->after('name');
            });
        }
    }
};
```

### `database/migrations/2026_11_04_000013_drop_nik_from_employees_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->dropUnique('employees_nik_unique');
        });

        Schema::table('employees', function (Blueprint $table) {
            $table->dropColumn('nik');
        });
    }

    public function down(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->string('nik', 30)->nullable()->unique()->after('id');
        });
    }
};
```

### `database/migrations/2026_11_04_000014_add_role_and_employee_to_users_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('role', 20)->default('employee')->after('email');
            $table->foreignId('employee_id')->nullable()->unique()->after('role')->constrained()->nullOnDelete();
        });

        DB::table('users')->update(['role' => 'admin']);
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropForeign(['employee_id']);
            $table->dropUnique(['employee_id']);
            $table->dropColumn(['role', 'employee_id']);
        });
    }
};
```

### `database/migrations/2026_11_04_000015_create_attendances_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('attendances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('employee_id')->constrained()->cascadeOnDelete();
            $table->foreignId('office_location_id')->nullable()->constrained()->nullOnDelete();
            $table->date('date');
            $table->time('check_in_time');
            $table->string('status', 20);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->unsignedInteger('distance_m');
            $table->string('source', 20)->default('web');
            $table->timestamps();

            $table->unique(['employee_id', 'date']);
            $table->index('date');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('attendances');
    }
};
```

### `database/migrations/2026_11_05_000001_add_photo_path_to_attendances_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('attendances', function (Blueprint $table) {
            $table->string('photo_path', 500)->nullable()->after('distance_m');
        });
    }

    public function down(): void
    {
        Schema::table('attendances', function (Blueprint $table) {
            $table->dropColumn('photo_path');
        });
    }
};
```

### `database/migrations/2026_11_16_000001_create_device_tokens_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('device_tokens', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('token')->unique();
            $table->string('platform', 20)->default('android');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('device_tokens');
    }
};
```

### `database/migrations/2026_11_17_000001_add_work_schedule_to_office_locations_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->json('work_days')->nullable()->after('radius_m');
            $table->string('work_start_time', 5)->nullable()->after('work_days');
        });
    }

    public function down(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->dropColumn(['work_days', 'work_start_time']);
        });
    }
};
```

### `database/migrations/2026_11_25_000001_create_employee_office_location_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employee_office_location', function (Blueprint $table) {
            $table->id();
            $table->foreignId('employee_id')->constrained()->cascadeOnDelete();
            $table->foreignId('office_location_id')->constrained()->cascadeOnDelete();
            $table->timestamps();

            $table->unique(['employee_id', 'office_location_id']);
        });

        $now = now();

        foreach (DB::table('employees')->whereNotNull('office_location_id')->get() as $employee) {
            DB::table('employee_office_location')->insertOrIgnore([
                'employee_id' => $employee->id,
                'office_location_id' => $employee->office_location_id,
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('employee_office_location');
    }
};
```

### `database/migrations/2026_11_28_000001_add_work_start_time_2_to_office_locations_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->string('work_start_time_2', 5)->nullable()->after('work_start_time');
        });
    }

    public function down(): void
    {
        Schema::table('office_locations', function (Blueprint $table) {
            $table->dropColumn('work_start_time_2');
        });
    }
};
```

### `database/migrations/2026_11_30_000001_add_work_start_times_to_employees_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->string('work_start_time', 5)->nullable()->after('office_location_id');
            $table->string('work_start_time_2', 5)->nullable()->after('work_start_time');
            $table->string('work_start_time_3', 5)->nullable()->after('work_start_time_2');
        });
    }

    public function down(): void
    {
        Schema::table('employees', function (Blueprint $table) {
            $table->dropColumn([
                'work_start_time',
                'work_start_time_2',
                'work_start_time_3',
            ]);
        });
    }
};
```

### `database/migrations/2026_12_03_000001_add_type_and_note_to_attendances_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('attendances', function (Blueprint $table) {
            $table->string('attendance_type', 20)->default('office')->after('status');
            $table->string('field_note', 255)->nullable()->after('distance_m');
        });
    }

    public function down(): void
    {
        Schema::table('attendances', function (Blueprint $table) {
            $table->dropColumn(['attendance_type', 'field_note']);
        });
    }
};
```

