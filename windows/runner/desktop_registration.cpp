#include "desktop_registration.h"
#include <shlobj.h>
#include <shobjidl.h>

std::wstring ZapWide(const std::string& text) {
  int count = MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, nullptr, 0);
  if (count <= 0) return L"";
  std::wstring result(count, L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, result.data(), count);
  result.resize(count - 1);
  return result;
}
std::wstring ZapExecutable() {
  std::wstring path(32768, L'\0');
  DWORD size = GetModuleFileNameW(nullptr, path.data(), static_cast<DWORD>(path.size()));
  path.resize(size);
  return path;
}
bool SetZapStartup(bool enabled) {
  HKEY key;
  if (RegCreateKeyExW(HKEY_CURRENT_USER,
      L"Software\\Microsoft\\Windows\\CurrentVersion\\Run", 0, nullptr, 0,
      KEY_SET_VALUE, nullptr, &key, nullptr) != ERROR_SUCCESS) return false;
  std::wstring command = L"\"" + ZapExecutable() + L"\" --tray";
  LONG status = enabled ? RegSetValueExW(key, L"Zap", 0, REG_SZ,
      reinterpret_cast<const BYTE*>(command.c_str()),
      static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t))) :
      RegDeleteValueW(key, L"Zap");
  RegCloseKey(key);
  return status == ERROR_SUCCESS || (!enabled && status == ERROR_FILE_NOT_FOUND);
}
bool SetZapSendTo(bool enabled) {
  PWSTR folder = nullptr;
  if (FAILED(SHGetKnownFolderPath(FOLDERID_SendTo, 0, nullptr, &folder))) return false;
  std::wstring path = std::wstring(folder) + L"\\Zap.lnk";
  CoTaskMemFree(folder);
  if (!enabled) return DeleteFileW(path.c_str()) || GetLastError() == ERROR_FILE_NOT_FOUND;
  IShellLinkW* link = nullptr;
  if (FAILED(CoCreateInstance(CLSID_ShellLink, nullptr, CLSCTX_INPROC_SERVER,
      IID_IShellLinkW, reinterpret_cast<void**>(&link)))) return false;
  auto executable = ZapExecutable();
  HRESULT status = link->SetPath(executable.c_str());
  if (SUCCEEDED(status)) status = link->SetArguments(L"--send");
  if (SUCCEEDED(status)) status = link->SetIconLocation(executable.c_str(), 0);
  IPersistFile* file = nullptr;
  if (SUCCEEDED(status)) status = link->QueryInterface(IID_IPersistFile,
      reinterpret_cast<void**>(&file));
  if (SUCCEEDED(status)) status = file->Save(path.c_str(), TRUE);
  if (file) file->Release();
  link->Release();
  return SUCCEEDED(status);
}
