#!/data/data/com.termux/files/usr/bin/bash
# setup.sh - Tự động cài môi trường và tải QH Boost Pro trên Termux

_qh_setup() {
  local MAIN_URL="https://raw.githubusercontent.com/cactovietnam/boost-device/main/qh_boost_pro.main"
  local INSTALL_DIR="/data/data/com.termux/files/home/qh_boost"
  local BIN_FILE="$INSTALL_DIR/main"
  local SHORTCUT="/data/data/com.termux/files/usr/bin/qhboost"

  echo "[*] Đang kiểm tra công cụ cần thiết..."
  # Chỉ cài thêm nếu thiếu, tránh chạy pkg upgrade làm treo máy cloud mới
  local need=""
  for cmd in curl sed grep clear pkill; do
    command -v "$cmd" >/dev/null 2>&1 || need="$need $cmd"
  done
  if [ -n "$need" ]; then
    pkg update -y >/dev/null 2>&1
    pkg install -y curl coreutils sed grep ncurses-utils procps >/dev/null 2>&1
  fi

  echo "[*] Đang tải script vào $INSTALL_DIR..."
  mkdir -p "$INSTALL_DIR"
  local TMP="$BIN_FILE.new"
  if ! curl -fsSL --retry 3 --connect-timeout 15 "$MAIN_URL" -o "$TMP"; then
    echo "[!] Tải thất bại. Kiểm tra lại mạng hoặc link MAIN_URL."
    rm -f "$TMP"; return 1
  fi
  sed -i 's/\r$//' "$TMP"
  if ! [ -s "$TMP" ] || ! sh -n "$TMP"; then
    echo "[!] File tải về lỗi cú pháp, giữ nguyên bản cũ."
    rm -f "$TMP"; return 1
  fi
  chmod 755 "$TMP" && mv -f "$TMP" "$BIN_FILE" || return 1

  # Tạo thêm lệnh tắt 'qhboost' để lần sau gõ gọn trong Termux
  cat << 'EOF' > "$SHORTCUT"
#!/data/data/com.termux/files/usr/bin/bash
su -c "export PATH=\$PATH:/data/data/com.termux/files/usr/bin && export TERM=xterm-256color && /data/data/com.termux/files/home/qh_boost/main $*"
EOF
  chmod 755 "$SHORTCUT"

  # Kiểm tra nhanh quyền root (hiện bảng xin quyền Magisk/SuperSU luôn lúc setup)
  echo "[*] Kiểm tra quyền Root..."
  if su -c "id -u" 2>/dev/null | grep -q "^0$"; then
    echo "[+] Root OK!"
  else
    echo "[!] Chưa cấp quyền Root cho Termux. Hãy bật Root trong cài đặt Cloud Phone."
  fi

  echo ""
  echo "=================================================="
  echo "[+] SETUP HOÀN TẤT!"
  echo "    Chạy nhanh bằng lệnh: qhboost"
  echo "    Hoặc dùng lệnh Run tool (all cloud with root)."
  echo "=================================================="
}

_qh_setup
