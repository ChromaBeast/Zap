#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"
#include <shellapi.h>
#include <string>

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  wchar_t user[256]; DWORD length = 256;
  if (!GetUserNameW(user, &length)) return EXIT_FAILURE;
  std::wstring mutex_name = std::wstring(L"Local\\Zap-") + user;
  HANDLE instance_mutex = CreateMutexW(nullptr, FALSE, mutex_name.c_str());
  if (!instance_mutex) return EXIT_FAILURE;
  if (GetLastError() == ERROR_ALREADY_EXISTS) {
    HWND existing = nullptr;
    for (int retry = 0; retry < 100 && !existing; ++retry) {
      existing = FindWindowW(nullptr, L"zap");
      if (!existing) Sleep(50);
    }
    if (existing) {
      auto raw = GetCommandLineW();
      COPYDATASTRUCT data{0x5a4150,
        static_cast<DWORD>((wcslen(raw) + 1) * sizeof(wchar_t)), raw};
      DWORD_PTR response = FALSE;
      for (int retry = 0; retry < 50 && response != TRUE; ++retry) {
        SendMessageTimeoutW(existing, WM_COPYDATA, 0,
            reinterpret_cast<LPARAM>(&data), SMTO_ABORTIFHUNG, 1000, &response);
        if (response != TRUE) Sleep(100);
      }
    }
    CloseHandle(instance_mutex);
    return existing ? EXIT_SUCCESS : EXIT_FAILURE;
  }
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"zap", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  CloseHandle(instance_mutex);
  return EXIT_SUCCESS;
}
