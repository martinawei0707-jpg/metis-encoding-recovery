# metis-encoding-recovery

[METIS](https://github.com/codedriven101/metis) 的 Linux 關卡映像：企業資安事件應變——登入密碼復原與編碼辨識。學生以 `student` 登入工程師的電腦，閱讀交接文件與操作紀錄，用 `tr` 與 `base64` 還原三套系統的登入密碼，並理解「編碼不等於加密」。

## 映像

```
ghcr.io/martinawei0707-jpg/metis-encoding-recovery:v1.0.0
```

推 `v*` tag 時由 GitHub Actions（`.github/workflows/build-image.yml`）建置並推到 ghcr，job summary 會印出含 `@sha256:` 的完整名稱。

## 在關卡編輯器怎麼填

| 欄位 | 填什麼 |
| :-- | :-- |
| 目標 → 類型 | Linux 主機 |
| 映像 | `ghcr.io/martinawei0707-jpg/metis-encoding-recovery:v1.0.0` |
| 登入使用者 | `student`（預設） |
| shell | `/bin/bash`（預設） |
| 難度／預估時間 | easy／10m |

題目共三題，依序作答。答案格式為 `Metis{密碼}`，都不要勾「忽略大小寫」。

### 第 1 題

- **題目標題**：還原員工管理系統密碼
- **題目說明**：

  > 公司內部系統出現異常登入，工程師緊急重設了密碼後被調走，只留下交接筆記。打開平板的「目標主機」終端機，閱讀家目錄的 `notes.txt`，找出**員工管理系統**的密碼。

- **答案**：`Metis{Staff2026Restore}`
- **提示**：
  1. 密碼放在名稱以 `.` 開頭的隱藏檔，`ls` 預設不會列出來。試試 `ls -a`，再用 `cat ~/.env` 讀出內容。（扣分 0.1）
  2. 這種「字母位移 13 個位置」叫 ROT13，同一個指令再做一次就會還原：`echo 'Zrgvf{Fgnss2026Erfgber}' | tr 'A-Za-z' 'N-ZA-Mn-za-m'`（扣分 0.3）

### 第 2 題

- **題目標題**：還原內部文件系統密碼
- **題目說明**：

  > 找出**內部文件系統**的密碼。這次工程師用了另一種方式處理，看看操作紀錄怎麼說。

- **答案**：`Metis{DocsSafe@1130}`
- **提示**：
  1. 「用 64 個字元組成的編碼」就是 Base64，結果只會出現大小寫英文、數字、`+`、`/`，結尾常有 `=`。`base64 --help` 裡找找看哪個參數是「解碼」（decode）。（扣分 0.1）
  2. 把 `.env` 裡 `DOCUMENT_SYSTEM_PASSWORD=` 後面的值交給 `base64 -d`：`echo 'TWV0aXN7RG9jc1NhZmVAMTEzMH0=' | base64 -d`（扣分 0.3）

### 第 3 題

- **題目標題**：還原緊急管理系統密碼
- **題目說明**：

  > 最後一套**緊急管理系統**的密碼被處理了兩次。想想看：穿衣服是先穿襯衫再穿外套，脫的時候順序是什麼？

- **答案**：`Metis{Emergency#Recover7}`
- **提示**：
  1. 工程師是「先 ROT13、再 Base64」，還原時要反過來：先 Base64 解碼，再 ROT13。順序錯了會得到亂碼。（扣分 0.1）
  2. 用管線 `|` 把兩個指令串起來：`echo 'WnJndmZ7UnpyZXRyYXBsI0VycGJpcmU3fQ==' | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m'`（扣分 0.3）

### 建議的關卡結尾訊息

> 恭喜完成系統復原！但請注意：ROT13 和 Base64 都只是「編碼」，不是「加密」——只要知道處理方式，任何人都能在幾秒內還原，就像你剛剛做的一樣，編碼好幾層也一樣不安全。真實企業中，密碼應該用雜湊（如 bcrypt、Argon2）儲存，機密資訊交給密碼管理工具保管，交接時走正式的密碼重設流程。

## 映像裡有什麼

| 路徑 | 擁有者／權限 | 用途 |
| :-- | :-- | :-- |
| `/home/student/notes.txt`、`todo.txt` | student / 644 | 用 `ls` 看得到的普通檔案：交接筆記（三組密碼的處理方式，附 `tr` 指令與 `base64` 指令名稱）與待辦清單 |
| `/home/student/.env` | student / 600 | 隱藏檔，三組編碼過的密碼在這裡 |

- 沒有 `CMD`：METIS 的 Linux 主機目標會讓容器保持運作（`keep_alive`），映像自己的 CMD／ENTRYPOINT 不會執行。
- 映像必須有 `/bin/sh`、`sleep`、登入使用者與 shell；本關以 `debian:stable-slim` 為基底，內建 `tr`、`base64`，不需 sudo、不連外網。
- 設定 `LANG=C.UTF-8`，中文交接筆記可以正常顯示；檔名全用英文，學生不必切換中文輸入法。
- 為了壓在 10 分鐘內：第 1 題直接提供 `tr` 指令，讓學生把時間花在理解而不是打長指令上。

## 改成自己的題目

1. 改 `home/` 裡的檔案與 `Dockerfile` 的 `COPY`（用 `--chown`、`--chmod` 設定擁有者與權限）。換密碼時用下面的指令產生 `.env` 的三行內容（`printf '%s'` 避免把換行也編進去）：

   ```sh
   rot13() { tr 'A-Za-z' 'N-ZA-Mn-za-m'; }
   echo "EMPLOYEE_SYSTEM_PASSWORD=$(printf '%s' 'Metis{新密碼1}' | rot13)"
   echo "DOCUMENT_SYSTEM_PASSWORD=$(printf '%s' 'Metis{新密碼2}' | base64)"
   echo "EMERGENCY_SYSTEM_PASSWORD=$(printf '%s' 'Metis{新密碼3}' | rot13 | base64)"
   ```

2. 本機確認：

   ```sh
   docker build -t encoding-recovery:dev .
   docker run --rm -it -u student -w /home/student encoding-recovery:dev bash
   ```

3. 推一個新 tag（例如 `v1.1.0`），把編輯器的映像改成新 tag，重新自動檢查與試玩。
