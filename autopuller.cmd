@echo off
setlocal EnableDelayedExpansion

REM ============================================
REM Automatic Git Puller - Windows
REM ============================================

REM Initialize variables
set "CONFIG_FILE=root_folder.txt"
set "DRY_RUN=false"
set "VERBOSE=false"
set "SUCCESS_COUNT=0"
set "ERROR_COUNT=0"
set "SKIP_COUNT=0"

REM Parse command line arguments
:parse_args
if "%~1"=="" goto end_parse_args
if /i "%~1"=="--dry-run" (
    set "DRY_RUN=true"
    shift
    goto parse_args
)
if /i "%~1"=="-d" (
    set "DRY_RUN=true"
    shift
    goto parse_args
)
if /i "%~1"=="--verbose" (
    set "VERBOSE=true"
    shift
    goto parse_args
)
if /i "%~1"=="-v" (
    set "VERBOSE=true"
    shift
    goto parse_args
)
if /i "%~1"=="--help" goto show_help
if /i "%~1"=="-h" goto show_help
echo [31mError: Unknown option '%~1'[0m
echo Use --help for usage information
pause
exit /b 1

:show_help
echo Usage: %~nx0 [OPTIONS]
echo.
echo Options:
echo   --dry-run, -d    Show what would be done without making changes
echo   --verbose, -v    Show detailed output
echo   --help, -h       Show this help message
echo.
echo Configuration:
echo   Create a 'root_folder.txt' file with the path to your repositories directory
exit /b 0

:end_parse_args

REM Record start time
set "START_TIME=%time%"

REM Check if root_folder.txt exists
if not exist "%CONFIG_FILE%" (
    echo [31m[X] Error: %CONFIG_FILE% not found![0m
    echo [33m    Please create %CONFIG_FILE% with the path to your repositories directory[0m
    pause
    exit /b 1
)

REM Read and trim root folder path (remove spaces and newlines)
set /p root_folder=<%CONFIG_FILE%
set "root_folder=!root_folder: =!"

REM Check if root folder exists
if not exist "!root_folder!" (
    echo [31m[X] Error: Root folder '!root_folder!' does not exist![0m
    echo [33m    Please verify the path in %CONFIG_FILE%[0m
    pause
    exit /b 1
)

REM Header
echo.
echo [36m==========================================================================[0m
echo [36m              Automatic Git Repository Puller - Windows                 [0m
echo [36m==========================================================================[0m
echo.

if "!DRY_RUN!"=="true" (
    echo [33m[DRY RUN MODE - No changes will be made][0m
    echo.
)

echo [34mRoot folder: !root_folder![0m
echo [34mStarted at:  %date% %time%[0m
echo.
echo [36m--------------------------------------------------------------------------[0m
echo.

REM Count total repositories
set "REPO_COUNT=0"
for /d %%D in ("!root_folder!\*") do (
    if exist "%%D\.git" (
        set /a REPO_COUNT+=1
    )
)
echo [34mFound !REPO_COUNT! Git repositories[0m
echo.

REM Process each directory
for /d %%D in ("!root_folder!\*") do (
    if exist "%%D\.git" (
        echo [36m[Processing: %%~nxD][0m

        if "!DRY_RUN!"=="true" (
            echo [33m  [DRY RUN] Would fetch and pull: %%D[0m
            set /a SUCCESS_COUNT+=1
        ) else (
            pushd "%%D" 2>nul
            if errorlevel 1 (
                echo [31m  [X] Failed to enter directory[0m
                set /a ERROR_COUNT+=1
            ) else (
                REM Get current branch
                for /f "tokens=*" %%B in ('git rev-parse --abbrev-ref HEAD 2^>nul') do set "current_branch=%%B"

                if "!VERBOSE!"=="true" (
                    echo [34m  Branch: !current_branch![0m
                )

                REM Fetch from origin
                git fetch origin >nul 2>&1
                if errorlevel 1 (
                    echo [31m  [X] Failed to fetch from origin[0m
                    set /a ERROR_COUNT+=1
                    popd
                    goto next_repo
                )

                REM Check if update is needed
                for /f "tokens=*" %%L in ('git rev-parse @ 2^>nul') do set "LOCAL=%%L"
                for /f "tokens=*" %%R in ('git rev-parse @{u} 2^>nul') do set "REMOTE=%%R"

                if "!LOCAL!"=="!REMOTE!" (
                    echo [32m  [OK] Already up-to-date[0m
                    set /a SUCCESS_COUNT+=1
                ) else (
                    REM Pull changes
                    git pull >nul 2>&1
                    if errorlevel 1 (
                        echo [31m  [X] Failed to pull changes[0m
                        if "!VERBOSE!"=="true" (
                            git pull
                        )
                        set /a ERROR_COUNT+=1
                    ) else (
                        echo [32m  [OK] Successfully updated[0m
                        set /a SUCCESS_COUNT+=1
                    )
                )

                popd
            )
        )
    ) else (
        if "!VERBOSE!"=="true" (
            echo [33m[Skip: %%~nxD (not a Git repository)][0m
        )
        set /a SKIP_COUNT+=1
    )

    :next_repo
    echo.
)

REM Calculate duration
set "END_TIME=%time%"

REM Summary
echo [36m==========================================================================[0m
echo [36m                              SUMMARY[0m
echo [36m==========================================================================[0m
echo.
echo [32m[OK] Successful: !SUCCESS_COUNT![0m
echo [31m[X]  Errors:     !ERROR_COUNT![0m
echo [33m[-]  Skipped:    !SKIP_COUNT![0m
echo.
echo [34mStarted:   %START_TIME%[0m
echo [34mCompleted: %END_TIME%[0m
echo.

REM Exit with appropriate status
if !ERROR_COUNT! gtr 0 (
    echo [33mCompleted with errors[0m
    echo.
    pause
    exit /b 1
) else (
    echo [32mAll operations completed successfully![0m
    echo.
    pause
    exit /b 0
)

endlocal
