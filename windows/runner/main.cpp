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

// Whether both paths name one file. The same executable can be reached through
// a junction, a mapped drive or a short name, so differing text is not enough.
bool IsSameFile(const std::wstring& first, const std::wstring& second) {
  if (first.empty() || second.empty()) return false;
  if (CompareStringOrdinal(first.c_str(), -1, second.c_str(), -1, TRUE) ==
      CSTR_EQUAL) {
    return true;
  }
  const std::wstring* paths[2] = {&first, &second};
  HANDLE files[2] = {INVALID_HANDLE_VALUE, INVALID_HANDLE_VALUE};
  BY_HANDLE_FILE_INFORMATION info[2] = {};
  bool known = true;
  // Both stay open until compared, because an ID can be reused after a delete.
  for (int i = 0; i < 2 && known; ++i) {
    files[i] = CreateFileW(
        paths[i]->c_str(), FILE_READ_ATTRIBUTES,
        FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
        OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    known = files[i] != INVALID_HANDLE_VALUE &&
            GetFileInformationByHandle(files[i], &info[i]);
  }
  for (HANDLE file : files) {
    if (file != INVALID_HANDLE_VALUE) CloseHandle(file);
  }
  return known &&
         info[0].dwVolumeSerialNumber == info[1].dwVolumeSerialNumber &&
         info[0].nFileIndexHigh == info[1].nFileIndexHigh &&
         info[0].nFileIndexLow == info[1].nFileIndexLow;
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
    if (IsSameFile(path, own)) return window;
  }
  return nullptr;
}

// Sends this command line to the running Zap. Returns whether one was found.
bool HandOverCommandLine() {
  wchar_t* raw = GetCommandLineW();
  COPYDATASTRUCT data{0x5a4150,
      static_cast<DWORD>((wcslen(raw) + 1) * sizeof(wchar_t)), raw};
  bool found = false;
  int waits = 0;
  int sends = 0;
  while (waits < 100 && sends < 50) {
    // Looked up again before every attempt: if Zap has quit since the last
    // one, its window handle may belong to another program now.
    HWND existing = FindRunningZap();
    if (!existing) {
      ++waits;
      Sleep(50);
      continue;
    }
    found = true;
    ++sends;
    DWORD_PTR response = FALSE;
    SendMessageTimeoutW(existing, WM_COPYDATA, 0,
        reinterpret_cast<LPARAM>(&data), SMTO_ABORTIFHUNG, 1000, &response);
    if (response == TRUE) break;
    Sleep(100);
  }
  return found;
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
    const bool found = HandOverCommandLine();
    CloseHandle(instance_mutex);
    return found ? EXIT_SUCCESS : EXIT_FAILURE;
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
