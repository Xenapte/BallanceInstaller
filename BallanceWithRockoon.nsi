!include MUI2.nsh
!include LogicLib.nsh
!include Sections.nsh

Outfile "BallanceWithRockoonInstaller.exe"
Name "$(TITLE_Ballance)"
Unicode true
ManifestDPIAware true
BrandingText "$(TITLE_Installer)"

SetCompress auto
SetCompressor /final /solid lzma ; use the 7-zip compression
SetCompressorDictSize 64

!define MUI_ICON "Resources\Ballance.ico"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP "Ballance\Bin\splash.bmp"
!define MUI_HEADERIMAGE_BITMAP_STRETCH AspectFitHeight

!define MUI_ABORTWARNING
!define MUI_LANGDLL_ALLLANGUAGES

!define MUI_WELCOMEPAGE_TEXT "$(TEXT_Welcome)"

; !define MUI_FINISHPAGE_NOAUTOCLOSE
!define MUI_FINISHPAGE_NOREBOOTSUPPORT
!define MUI_FINISHPAGE_SHOWREADME "$InstDir\Readme.pdf"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "$(TEXT_FinishRun)"
!define MUI_FINISHPAGE_RUN_FUNCTION runBallance ; Custom working directory
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_FINISHPAGE_LINK "$(LINK_Help)"
!define MUI_FINISHPAGE_LINK_LOCATION "$InstDir\help\help_eng.htm"

!define /date COMPILATION_TIMESTAMP "%Y-%m-%d %H:%M:%S"

RequestExecutionLevel user
; SetShellVarContext all
InstallDir "$LOCALAPPDATA\Programs\Ballance"

!insertmacro MUI_PAGE_WELCOME
; !insertmacro MUI_PAGE_LICENSE "${NSISDIR}\Docs\Modern UI\License.txt"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_PAGE_CUSTOMFUNCTION_SHOW finishPageShow
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "SimpChinese"

!insertmacro MUI_RESERVEFILE_LANGDLL


Section "Ballance" SecBallance

  ${If} ${FileExists} "$InstDir\*"
    MessageBox MB_YESNO "$(WARN_DirectoryExists)" IDYES true IDNO false
    false:
      Abort
    true:
  ${EndIf}

  SetDetailsPrint both
  SetOutPath $InstDir
  DetailPrint "Extracting Ballance..."
  File /r /x "*.gitignore" /x "*.gitkeep" "Ballance\*.*"

;   Prevent Windows scaling Ballance and making everything blurry
;  DetailPrint "Setting DPI override..."
;  WriteRegStr "HKCU" "Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" "$InstDir\Bin\Player.exe" "~ HIGHDPIAWARE"

SectionEnd

Section "Ballance Mod Loader" SecBML

  SetDetailsPrint both
  SetOutPath $InstDir
  DetailPrint "Extracting BMLPlus..."
  File /r "BMLPlus\*.*"

SectionEnd

Section /o "$(TITLE_BMLExtra)" SecBMLExtra

  SetDetailsPrint both
  SetOutPath $InstDir
  DetailPrint "Extracting extra mods for BMLPlus..."
  File /r "BMLPlus_Extra\*.*"

SectionEnd

Section "$(TITLE_Rockoon)" SecRockoon

  SetDetailsPrint both
  SetOutPath $InstDir
  DetailPrint "Extracting Rockoon launcher..."
  File "RockoonLite.exe"

SectionEnd

Section "Visual C++ Redistributable" SecVCRedist

  DetailPrint "Installing Visual C++ Redistributable..."
  SetOutPath "$TEMP"
  File "Redist\VC_redist.x86.exe"
  ExecWait '"$TEMP\VC_redist.x86.exe" /install /quiet /norestart' $0
  IntCmp $0 0 VCInstallSuccess
  IntCmp $0 3010 VCInstallRebootNeeded
    MessageBox MB_OK "$(ERROR_VCRedistInstallFailure)"
    Goto End

VCInstallRebootNeeded:
  DetailPrint "Visual C++ Redistributable installed successfully, but a reboot is required."
  SetRebootFlag true
  Goto End

VCInstallSuccess:
  DetailPrint "Visual C++ Redistributable installed successfully."

End:
  Delete "$TEMP\VC_redist.x86.exe"

SectionEnd

SectionGroup /e "$(TITLE_Shortcut)" SecShortcut

  Section "$(TITLE_ShortcutRockoon)" SecShortcutRockoon

    ${If} ${FileExists} "$InstDir\RockoonLite.exe"
      SetOutPath "$InstDir"
      CreateShortCut "$Desktop\$(SHORTCUT_Rockoon).lnk" "$InstDir\RockoonLite.exe"
    ${EndIf}

  SectionEnd

  Section "$(TITLE_ShortcutDirect)" SecShortcutDirect

    SetOutPath "$InstDir\Bin"
    CreateShortCut "$Desktop\$(SHORTCUT_Direct).lnk" "$InstDir\Bin\Player.exe"
    SetOutPath "$InstDir"

  SectionEnd

SectionGroupEnd

Var WasRockoonSelected
Var SavedShortcutRockoon

Function .onInit
  !insertmacro MUI_LANGDLL_DISPLAY
  StrCpy $WasRockoonSelected 1
  StrCpy $SavedShortcutRockoon 1
FunctionEnd

Function .onSelChange
  ${If} ${SectionIsSelected} ${SecRockoon}
    ${If} $WasRockoonSelected == 0
      ${If} $SavedShortcutRockoon == 1
        !insertmacro SelectSection ${SecShortcutRockoon}
      ${EndIf}
      StrCpy $WasRockoonSelected 1
    ${EndIf}
  ${Else}
    ${If} $WasRockoonSelected == 1
      ${If} ${SectionIsSelected} ${SecShortcutRockoon}
        StrCpy $SavedShortcutRockoon 1
      ${Else}
        StrCpy $SavedShortcutRockoon 0
      ${EndIf}
      StrCpy $WasRockoonSelected 0
    ${EndIf}
    !insertmacro UnselectSection ${SecShortcutRockoon}
  ${EndIf}
FunctionEnd

Function finishPageShow
  ${IfNot} ${FileExists} "$InstDir\RockoonLite.exe"
    ${NSD_SetText} $mui.FinishPage.Run "$(TEXT_FinishRunDirect)"
  ${EndIf}
FunctionEnd

Function runBallance
  ${If} ${FileExists} "$InstDir\RockoonLite.exe"
    SetOutPath "$InstDir"
    Exec "$InstDir\RockoonLite.exe"
  ${Else}
    SetOutPath "$InstDir\Bin"
    Exec "$InstDir\Bin\Player.exe"
  ${EndIf}
FunctionEnd

LangString ERROR_VCRedistInstallFailure ${LANG_ENGLISH} "Failed to install Visual C++ Redistributable. Please install it manually."
LangString ERROR_VCRedistInstallFailure ${LANG_SIMPCHINESE} "安装 Visual C++ Redistributable 失败。请手动安装。"

LangString WARN_DirectoryExists ${LANG_ENGLISH} `"$InstDir" directory already exists, continue installing anyways?`
LangString WARN_DirectoryExists ${LANG_SIMPCHINESE} `"$InstDir" 目录已经存在，仍然要继续安装吗？`

LangString TITLE_Ballance ${LANG_ENGLISH} "Ballance"
LangString TITLE_Ballance ${LANG_SIMPCHINESE} "Ballance (平衡球)"

LangString TITLE_Installer ${LANG_ENGLISH} "Ballance/Rockoon Modern Repack with NSIS ${NSIS_VERSION} - ${COMPILATION_TIMESTAMP}"
LangString TITLE_Installer ${LANG_SIMPCHINESE} "Ballance/Rockoon 现代整合包 with NSIS ${NSIS_VERSION} - ${COMPILATION_TIMESTAMP}"

LangString TEXT_Welcome ${LANG_ENGLISH} "Setup will guide you through the installation of Ballance.$\r$\n$\r$\nThis installer also includes the Lite version of Rockoon (a launcher for Ballance), which is selected for installation by default. You can change this on the Components page.$\r$\n$\r$\nClick Next to continue."
LangString TEXT_Welcome ${LANG_SIMPCHINESE} "此程序将引导你完成 Ballance 的安装。$\r$\n$\r$\n本安装包还将默认安装 Rockoon 精简版（Ballance 启动器），你可以在组件页面中按需调整。$\r$\n$\r$\n单击“下一步”继续。"

LangString TEXT_FinishRun ${LANG_ENGLISH} "Run Rockoon Launcher"
LangString TEXT_FinishRun ${LANG_SIMPCHINESE} "运行 Rockoon 启动器"

LangString TEXT_FinishRunDirect ${LANG_ENGLISH} "Run Ballance"
LangString TEXT_FinishRunDirect ${LANG_SIMPCHINESE} "运行 Ballance"

LangString TITLE_BMLExtra ${LANG_ENGLISH} "Extra Mods"
LangString TITLE_BMLExtra ${LANG_SIMPCHINESE} "额外 Mod"

LangString TITLE_Rockoon ${LANG_ENGLISH} "Rockoon (Launcher)"
LangString TITLE_Rockoon ${LANG_SIMPCHINESE} "Rockoon（启动器）"

LangString TITLE_Shortcut ${LANG_ENGLISH} "Desktop Shortcuts"
LangString TITLE_Shortcut ${LANG_SIMPCHINESE} "桌面快捷方式"

LangString TITLE_ShortcutRockoon ${LANG_ENGLISH} "Rockoon Launcher"
LangString TITLE_ShortcutRockoon ${LANG_SIMPCHINESE} "Rockoon 启动器"

LangString TITLE_ShortcutDirect ${LANG_ENGLISH} "Launch Ballance Directly"
LangString TITLE_ShortcutDirect ${LANG_SIMPCHINESE} "直接启动 Ballance"

LangString SHORTCUT_Rockoon ${LANG_ENGLISH} "Rockoon Launcher"
LangString SHORTCUT_Rockoon ${LANG_SIMPCHINESE} "Rockoon 启动器"

LangString SHORTCUT_Direct ${LANG_ENGLISH} "Launch Ballance Directly"
LangString SHORTCUT_Direct ${LANG_SIMPCHINESE} "直接启动 Ballance"

LangString LINK_Help ${LANG_ENGLISH} "View Official Help Document"
LangString LINK_Help ${LANG_SIMPCHINESE} "查看官方帮助文档"

LangString DESC_SecBallance ${LANG_ENGLISH} "Core files for running the Ballance Game."
LangString DESC_SecBallance ${LANG_SIMPCHINESE} "Ballance 游戏运行的核心文件。"

LangString DESC_SecBML ${LANG_ENGLISH} "Ballance Mod Loader (Plus). Usually required for the game to run on modern systems."
LangString DESC_SecBML ${LANG_SIMPCHINESE} "Ballance Mod 加载器 (Plus)，使得游戏可以在现代系统上运行。"

LangString DESC_SecBMLExtra ${LANG_ENGLISH} "More optional mods for Ballance Mod Loader Plus."
LangString DESC_SecBMLExtra ${LANG_SIMPCHINESE} "适用于 Ballance Mod Loader Plus 的更多非必要 Mod。"

LangString DESC_SecRockoon ${LANG_ENGLISH} "Lite version of Rockoon. Rockoon is a launcher for Ballance that makes it easier to configure and launch the game. Installed in the Ballance root directory (optional)."
LangString DESC_SecRockoon ${LANG_SIMPCHINESE} "Rockoon 的精简版。Rockoon 是 Ballance 的启动器，用于更方便地配置与启动游戏。将安装至 Ballance 根目录下。"

LangString DESC_SecVCRedist ${LANG_ENGLISH} "Visual C++ Redistributable 2015-2019. Runtime library required for running the game."
LangString DESC_SecVCRedist ${LANG_SIMPCHINESE} "Visual C++ Redistributable 2015-2019。游戏所依赖的运行库。"

LangString DESC_SecShortcut ${LANG_ENGLISH} "Create desktop shortcuts for Rockoon Launcher and direct Ballance launch."
LangString DESC_SecShortcut ${LANG_SIMPCHINESE} "在桌面上创建「Rockoon 启动器」和「直接启动 Ballance」快捷方式。"

LangString DESC_SecShortcutRockoon ${LANG_ENGLISH} "Create a desktop shortcut for Rockoon Launcher (requires Rockoon to be installed)."
LangString DESC_SecShortcutRockoon ${LANG_SIMPCHINESE} "在桌面上创建「Rockoon 启动器」快捷方式（需勾选安装 Rockoon 启动器）。"

LangString DESC_SecShortcutDirect ${LANG_ENGLISH} "Create a desktop shortcut to launch Ballance directly (Player.exe)."
LangString DESC_SecShortcutDirect ${LANG_SIMPCHINESE} "在桌面上创建「直接启动 Ballance」快捷方式（直接运行 Player.exe）。"


!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecBallance} $(DESC_SecBallance)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecBML} $(DESC_SecBML)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecBMLExtra} $(DESC_SecBMLExtra)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecRockoon} $(DESC_SecRockoon)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecVCRedist} $(DESC_SecVCRedist)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecShortcut} $(DESC_SecShortcut)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecShortcutRockoon} $(DESC_SecShortcutRockoon)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecShortcutDirect} $(DESC_SecShortcutDirect)
!insertmacro MUI_FUNCTION_DESCRIPTION_END
