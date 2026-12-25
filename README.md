# Refilling

Windows 開發環境佈建腳本。依序完成系統設定、應用程式安裝、Node.js、Python、Git、PowerShell 個人環境與 Windows Terminal 設定。

## 支援範圍

- **Windows Pro／Enterprise／Education**（第 1 階段需啟用 Hyper-V 與 Windows Sandbox 虛擬化功能），具備管理員權限及網路連線。
- 所有佈建腳本均可由內建 **Windows PowerShell 5.1** 或 **PowerShell 7** 執行。第 0 階段仍安裝 PowerShell 7，供日常 Terminal、快捷鍵，以及模組安裝、Terminal 設定與 AI 遠端安裝器子程序使用。
- 本流程以首次佈建為目標。失敗時停止並顯示錯誤；請確認原因後再執行，沒有整批復原或從中斷處自動續跑的機制。

## 開始使用

1. 將 `config.example.ps1` 複製為 `config.ps1`，填寫 Git 名稱、電子郵件及所需路徑，並維持 **UTF-8 with BOM** 編碼，讓 Windows PowerShell 5.1 正確讀取中文。`config.ps1` 已排除於版本控制。
2. 在專案目錄開啟內建 Windows PowerShell。首次執行請使用以下包含 `-ExecutionPolicy Bypass` 的完整指令：

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\0 - Set ExecutionPolicy - 手動執行.ps1'
   ```

   直接以 `&` 呼叫可能在腳本載入前就被執行原則阻擋，讓腳本內的 `Set-ExecutionPolicy` 無法執行。遇到 `running scripts is disabled` 或 `PSSecurityException` 時，請改用上方完整指令。

   引導會設定目前使用者的執行原則為 `Bypass`、確認 WinGet 並安裝 PowerShell 7。若缺少 App Installer，依錯誤訊息完成安裝後重試。

3. 關閉原視窗，從開始功能表新開一般權限的 **Windows PowerShell 5.1**（也可使用 PowerShell 7），切換至專案目錄：

   ```powershell
   & '.\1 - Set System.ps1'
   ```

   第 1、2 階段會自行開啟管理員視窗；請等該視窗中的腳本完成。第 1 階段只有輸入大寫 `Y` 才立即重新啟動，其他輸入都保留工作階段；如略過，請自行儲存工作並重新啟動後再進行第 2 階段。

4. 依序執行以下階段，每個階段完成後才繼續。第 2 階段安裝工具、第 3 階段安裝 Scoop、第 4 階段以 fnm 設定預設 LTS 版 Node.js 後，重新開啟一般權限的 PowerShell，讓後續命令取得新的 PATH。

   ```powershell
   & '.\2 - Install Applications (Winget).ps1'
   & '.\3 - Install Applications (Scoop).ps1'
   & '.\4 - fnm.ps1'
   & '.\5 - Other Install And Settings.ps1'
   ```

   上述指令請分次執行。Scoop 必須使用一般權限視窗；第 5 階段也應在目前使用者的一般權限視窗執行。

可從其他工作目錄以完整路徑呼叫腳本；設定檔與資源一律相對於腳本所在位置讀取。

## 各階段工作

| 腳本 | 工作 | 權限 |
| --- | --- | --- |
| `0 - Set ExecutionPolicy - 手動執行.ps1` | 設定執行原則、引導 WinGet 與 PowerShell 7 | 一般權限，安裝程式可能要求提權 |
| `1 - Set System.ps1` | 繁中／英文鍵盤、電源、剪貼簿、Print Screen、Explorer、長路徑、WSL2／Hyper-V／Sandbox | 自動提權；確認後才重新啟動 |
| `2 - Install Applications (Winget).ps1` | WinGet 應用清單、Visual Studio Build Tools | 自動提權 |
| `3 - Install Applications (Scoop).ps1` | Scoop、Maple Mono NF CN 字型、oh-my-posh | 一般權限 |
| `4 - fnm.ps1` | 以 fnm 安裝最新 LTS 版 Node.js 並寫入使用者預設 PATH | 一般權限 |
| `5 - Other Install And Settings.ps1` | NuGet 來源、dotnet-ef、uv 預設 Python、登入啟動、Git、PSReadLine、Terminal-Icons、個人 Profile、Terminal、git_worktree_copse | 一般權限 |

`Common.ps1`、`Test-Admin.ps1`、`ScriptHelpers.ps1` 與 `TerminalSettings.ps1` 是內部共用函式，不需自行執行。外部程式失敗會回報命令與結束碼並停止後續流程；DISM 的 `3010` 視為成功且需要重新啟動。

### 套件來源

第 2 階段統一透過 WinGet（`Winget Package/Tools.json` 與 `Microsoft.VisualStudio.BuildTools`）安裝，不再依賴 Chocolatey：

| 程式 | 安裝來源 | 套件 |
| --- | --- | --- |
| FFmpeg | WinGet community | `Gyan.FFmpeg` |
| AutoHotkey | WinGet community | `AutoHotkey.AutoHotkey`，不指定版本，使用來源最新可用版本 |
| Argus | WinGet community | `Ray-lea.Argus`，取代舊有 CoreTemp；背景常駐與接管工作管理員由其首次啟動精靈設定 |
| WinSCP | WinGet community | `WinSCP.WinSCP`，取代不在 WinGet 套件庫中的 FileZilla |
| fnm／uv | WinGet community | `Schniz.fnm`、`astral-sh.uv`，分別管理 Node.js 與 Python |
| LINE 桌面版 | WinGet Microsoft Store | `XPFCC4CD725961` |

套件清單位於 `Winget Package/Tools.json`。網路、下載或安裝失敗會停止，**不會自動改用另一個套件管理器重試**。新增套件時應先查證來源再修改清單。

### 個人環境與 Terminal

第 5 階段會透過 `uv` 安裝最新穩定版 Python 設為全域預設並更新使用者 `PATH`；同時將 AutoHotkey v2 腳本複製至目前使用者的 Startup，並從實際安裝位置建立 PowerToys 捷徑（不再建立 Flameshot 捷徑，也不為 Argus 建立 Startup 捷徑）。

第 4 階段會將 `fnm` 的 `aliases\default` 寫入使用者永久 `PATH`，供未載入 PowerShell 7 Profile 的工具與腳本使用；個人 Profile 位於 `$env:USERPROFILE\Microsoft.PowerShell_profile.ps1`，現有 Profile 會先備份，內容包含 oh-my-posh、Terminal-Icons、`fnm env --use-on-cd`（進入專案目錄自動依 `.nvmrc`／`.node-version` 切換 Node.js）、Docker、worktree 與支援參數轉發的 AI CLI 快捷函式。第 5 階段會透過 PowerShell 7 子程序安裝其使用者模組，並在新工作階段載入 Profile 時啟用歷史預測，避免使用 5.1 已載入的舊版 PSReadLine。

Terminal 使用穩定版 `Microsoft.WindowsTerminal_8wekyb3d8bbwe` 的 `LocalState\settings.json`，支援首次尚未產生設定檔的情況。從 5.1 執行時會交由 PowerShell 7 子程序讀寫，保留含註解的 JSONC 支援。更新前先驗證 JSON 與必要結構，保存原始備份，再寫入完整的新設定。損壞或不相容的結構會停止，不會以空設定覆蓋。

PowerShell 7 與 agent-dev 排在清單前兩位，使用 Maple Mono NF CN，並將 PowerShell 7 設為預設。既有 GUID、其他 profiles 與個人設定會保留；PS7 的個人 Profile 不會套用至舊版 Windows PowerShell。

## 設定檔

| 欄位 | 用途 |
| --- | --- |
| `GitName`、`GitEmail` | Git 名稱與電子郵件，不能空白 |
| `SshKeySource` | Optional SSH 金鑰來源資料夾 |
| `DesktopPath` | Optional 桌面位置，應填入實際存在的資料夾 |
| `ScoopCachePath` | Scoop 快取路徑 |

## 可選腳本

`Optional/` 腳本依需求個別執行，需先完成主流程，可使用 Windows PowerShell 5.1 或 PowerShell 7。

| 腳本 | 工作 |
| --- | --- |
| `Change Cursors.ps1` | 套用 Numix Dark 游標主題 |
| `Change Remote Port.ps1` | 修改遠端桌面連接埠及防火牆規則 |
| `Set Desktop.ps1` | 修改桌面資料夾位置 |
| `Set User Password.ps1` | 修改本機使用者密碼 |
| `Set-SSH.ps1` | 配置 SSH 金鑰與 ssh-agent |
| `Windows Button.ps1` | 隱藏關機與睡眠按鈕 |
| `set-asus-ime.ps1` | 設定已安裝的華碩注音輸入法；安裝由第 2 階段的 Store 套件處理 |
| `Setup AI Environment.ps1` | 安裝 Claude Code、Codex、GitHub Copilot、Antigravity，透過 npx 安裝 skills，並將 `Optional/global-instructions.md` 覆寫至各 CLI 全域指令檔 |

遠端桌面連接埠必須是 `1–65535` 的整數，驗證通過後才會更新登錄檔及防火牆。TCP、UDP 規則皆允許 **Private 與 Public** 網路；完成後需重新啟動電腦，腳本會顯示提醒。[Microsoft 改埠說明](https://learn.microsoft.com/en-us/windows-server/remote/remote-desktop-services/remotepc/change-listening-port)

SSH 會先確認來源資料夾及可辨識的 OpenSSH／PEM 私鑰，再複製並加入 ssh-agent。`config`、`known_hosts`、公鑰與 PuTTY `.ppk` 不會當成私鑰匯入；`ssh-add` 失敗會停止並保留錯誤訊息。

密碼確認區分大小寫，BSTR 緩衝區會在成功或失敗時清除。桌面設定必須指向現有資料夾，會修改目前使用者的桌面路徑並重啟 Explorer；請先自行搬移所需的桌面檔案，此腳本可使用一般權限。

AI 安裝流程會先檢查必要工具與指令檔。CLI 或 skills 安裝失敗時會停止後續同步；遠端 PowerShell 安裝器固定以 PowerShell 7 獨立程序執行，並檢查執行結果。完成後重新開啟終端機以取得更新後的 PATH。

## AutoHotkey v2 快捷鍵

`AutoHotKey/autohotkey.ahk` 使用 `#Requires AutoHotkey v2.0`，無法由 v1 執行。完成第 5 階段後，重新登入即可由 Startup 載入，也可自行雙擊腳本啟動。

| 快捷鍵 | 動作 |
| --- | --- |
| Ctrl + Win + Alt + A | 取消排程關機／重新啟動 |
| Ctrl + Win + Alt + R | 10 秒後強制重新啟動，保留原快捷鍵行為 |
| Ctrl + Win + Alt + S | 10 秒後強制關機，保留原快捷鍵行為 |
| Win + Alt + P | 輸入「，再麻煩協助 review & merge 感謝」 |
| Win + Alt + X | 載入個人 Profile 並進入 agent-dev 容器 |
| Win + Alt + C | 在 Explorer 所在資料夾開啟 PowerShell 7 |
| Win + Alt + Space | 同上，以管理員權限開啟 |
| Win + Alt + V | 以 VS Code 開啟 Explorer 所在資料夾 |

未處於 Explorer 實體資料夾時使用桌面。路徑中的空白、繁中、單引號與中括號會作為路徑字面值處理。Explorer 多分頁與 UAC 行為需在 Windows 實機驗收。

## Windows 實機驗收

實際安裝、登入啟動、Explorer、UAC、防火牆及重新啟動仍須在可拋棄的 Windows VM，分別以 Windows PowerShell 5.1 與 PowerShell 7 逐階段驗收。
