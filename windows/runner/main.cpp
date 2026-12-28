#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"
#include <shellapi.h>
#include <string>

namespace {

std::wstring ProcessImagePath(HANDLE process) {
  std::wstring path(32768, L'\0');
  DWORD size = static_cast<DWORD>(path.size());
  if (!QueryFullProcessImageNameW(process, 0, path.data(), &size)) return L"";
  path.resize(size);
  return path;
}

// Finds the window of the Zap that is already running. Any program can title a
// window "zap", so the window must belong to this same executable before it is
// sent the command line, which holds the paths of the files to send.
HWND FindRunningZap() {
  const std::wstring own = ProcessImagePath(GetCurrentProcess());
  if (own.empty()) return nullptr;
  HWND window = nullptr;
  for (int checked = 0; checked < 1000; ++checked) {
    // The class name is kWindowClassName in win32_window.cpp.
    window = FindWindowExW(nullptr, window, L"FLUTTER_RUNNER_WIN32_WINDOW",
                           L"zap");
    if (!window) return nullptr;
    DWORD process_id = 0;
    GetWindowThreadProcessId(window, &process_id);
    HANDLE process =
        OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process_id);
    if (!process) continue;
    const std::wstring path = ProcessImagePath(process);
    CloseHandle(process);
    if (CompareStringOrdinal(path.c_str(), -1, own.c_str(), -1, TRUE) ==
        CSTR_EQUAL) {
      return window;
    }
  }
  return nullptr;
}

}  // namespace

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
      existing = FindRunningZap();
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
