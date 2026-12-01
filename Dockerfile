# METIS Linux 關卡：企業資安事件應變——登入密碼復原與編碼辨識。
# 平台會讓容器保持運作（keep_alive），所以這裡不需要 CMD。
FROM debian:stable-slim

# 讓終端機正確顯示中文交接筆記
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

RUN useradd -m -s /bin/bash student

# 普通檔案：學生用 ls 看得到它們，卻看不到 .env
COPY --chown=student:student --chmod=0644 home/notes.txt home/todo.txt /home/student/
# 隱藏檔：編碼過的密碼，只有 student 自己讀得到
COPY --chown=student:student --chmod=0600 home/.env /home/student/.env
