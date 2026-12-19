Unicode true

!include "MUI2.nsh"

!ifndef BUILD_DIR
  !error "BUILD_DIR was not provided."
!endif
!ifndef OUTPUT_DIR
  !error "OUTPUT_DIR was not provided."
!endif

Name "Code Realm"
Caption "Code Realm Setup"
OutFile "${OUTPUT_DIR}\CodeRealm-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Code Realm"
InstallDirRegKey HKCU "Software\CodeRealm" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "Code Realm" SEC_MAIN
  SetOutPath "$INSTDIR"
  File /r "${BUILD_DIR}\*"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\CodeRealm" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm" "DisplayName" "Code Realm"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm" "DisplayVersion" "1.0.0-rc"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm" "UninstallString" "$INSTDIR\Uninstall.exe"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm" "NoRepair" 1

  CreateDirectory "$SMPROGRAMS\Code Realm"
  CreateShortcut "$SMPROGRAMS\Code Realm\Code Realm.lnk" "$INSTDIR\CodeRealm.exe"
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\Code Realm\Code Realm.lnk"
  RMDir "$SMPROGRAMS\Code Realm"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeRealm"
  DeleteRegKey HKCU "Software\CodeRealm"
  SetOutPath "$TEMP"
  RMDir /r "$INSTDIR"
SectionEnd
