# Refilling 專案規範

本文件僅規範 `Refilling` 專案本身的開發與維護。若規則與系統／工具全域指令衝突，**本專案檔案規範優先適用**。

> **注意檔案分工**：根目錄 `AGENTS.md` 專屬於 `Refilling` 儲存庫本身；供 [Setup AI Environment.ps1](./Optional/Setup%20AI%20Environment.ps1) 同步至各 AI CLI 使用者家目錄的全域開發規範範本位於 [Optional/global-instructions.md](./Optional/global-instructions.md)，修改時切勿混淆兩者職責。

## 專案結構

- **主佈建流程**：依序執行 `0 - Set ExecutionPolicy - 手動執行.ps1` 至 `5 - Other Install And Settings.ps1`。
- **內部共用模組**：`Common.ps1`、`Test-Admin.ps1`、`ScriptHelpers.ps1`、`TerminalSettings.ps1`。
- **可選工具腳本**：`Optional/*.ps1`。
- **設定與資源**：`config.example.ps1`（複製為不納入版控的 `config.ps1`）、`Winget Package/Tools.json`、`AutoHotKey/autohotkey.ahk`、`Cursors/`。

## 語言與相容性約束

1. **PowerShell 5.1 / 7 雙相容**
   - 所有佈建 `.ps1` 腳本必須同時能在內建 **Windows PowerShell 5.1** 與 **PowerShell 7** 執行，檔案開頭標註 `#requires -Version 5.1`。
   - 需要 PowerShell 7 專屬能力時（如含註解 JSONC 解析 `ConvertFrom-Json -AsHashtable`、安裝 PS7 使用者模組、執行外部遠端安裝腳本），一律透過第 0 階段安裝的 `pwsh` 獨立子程序執行。
2. **檔案編碼與換行**
   - 所有 `.ps1` 腳本必須維持 **UTF-8 with BOM** 編碼與 LF 換行，確保 Windows PowerShell 5.1 正確解析繁體中文字串。
   - `.md` 與 `.json` 檔案維持 **UTF-8（無 BOM）** 編碼。
3. **路徑與特殊字元安全**
   - 一律以 `$PSScriptRoot` 組合相對路徑，確保從任意工作目錄呼叫皆正常運作。
   - 檔案操作使用 `-LiteralPath`；將路徑傳入動態 PowerShell 命令或啟動引數時，須妥善跳脫空白、繁體中文、一般單引號、彎單引號及中括號。
4. **AutoHotkey 版本**
   - `AutoHotKey/autohotkey.ahk` 固定使用 AutoHotkey v2（`#Requires AutoHotkey v2.0`），不得混用 v1 語法。

## 錯誤處理與資源清理

- 預設啟用 `$ErrorActionPreference = 'Stop'`。
- 呼叫外部命令必須使用 `ScriptHelpers.ps1` 的 `Invoke-ExternalCommand` 驗證結束碼（僅在工具文件明確定義時透過 `-SuccessExitCodes` 放行，如 DISM 的 `3010`）。外部程式失敗即停止流程並顯示清楚的繁體中文錯誤訊息，**不自動改用其他套件管理器重試**。
- 針對暫存檔（遠端安裝器、設定檔原子寫入暫存檔）及敏感非受控記憶體（如 BSTR 密碼緩衝區），使用 `try ... finally` 確保無論成功或失敗皆完成清理。

## 套件、設定與文件同步

- 套件來源優先使用 WinGet（維護於 `Winget Package/Tools.json`）；僅在來源、版本或架構無相符套件時，才選用 Chocolatey 或 Scoop。
- 個人資訊與本機路徑一律透過 `config.ps1`（由 `config.example.ps1` 複製並由 `.gitignore` 排除）注入，不得硬編碼於腳本內。
- 變更腳本階段、權限需求、套件來源、設定欄位、`Optional/` 腳本或 AutoHotkey 快捷鍵時，必須同步更新 [README.md](./README.md)。

## 驗證與實機驗收

- 本專案**不設自動化單元測試框架**（無 `Tests/` 目錄），勿強行套用 TDD、DDD、CQRS、DI 或單檔單類型等後端應用程式規範。
- 每次變更完成後，須先執行靜態檢查：確認修改的 `.ps1` 維持 UTF-8 with BOM 編碼、路徑與括號配對正確（在具備 `pwsh` 的環境可使用 PowerShell AST Parser 檢查語法），且實作與 `README.md` 描述一致。
- 涉及 Windows 系統設定、套件安裝、Startup、Explorer、UAC、防火牆及重新啟動的變更，仍須於可拋棄的 Windows VM，分別以 Windows PowerShell 5.1 與 PowerShell 7 逐階段實機驗收。
