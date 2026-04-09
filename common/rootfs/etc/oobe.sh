#!/bin/bash
set -euo pipefail

DEFAULT_UID=1000

write_wsl_conf() {
  local username="$1"

  cat > /etc/wsl.conf <<EOF
[boot]
systemd=false

[user]
default=${username}
EOF

  chmod 0644 /etc/wsl.conf
  chown root:root /etc/wsl.conf
}

configure_user_sudo() {
  local username="$1"
  local sudoers_file="/etc/sudoers.d/90-${username}-wsl"

  usermod -aG sudo "${username}"

  printf '%s ALL=(ALL:ALL) ALL\n' "${username}" > "${sudoers_file}"
  chmod 0440 "${sudoers_file}"
  chown root:root "${sudoers_file}"

  visudo -cf "${sudoers_file}" >/dev/null
}

existing_user="$(getent passwd "${DEFAULT_UID}" | cut -d: -f1 || true)"
if [ -n "${existing_user}" ]; then
  chsh -s /bin/bash "${existing_user}" >/dev/null 2>&1 || true
  configure_user_sudo "${existing_user}"
  write_wsl_conf "${existing_user}"
  exec /bin/su - "${existing_user}"
fi

echo "Первичная настройка Astra WSL"
echo "Будет создан обычный пользователь с оболочкой /bin/bash."
echo "Для административных задач будет доступен sudo."
echo

while true; do
  read -rp "Имя пользователя: " username

  if [[ ! "${username}" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
    echo "Подходит шаблон: строчные латинские буквы, цифры, _ и -"
    continue
  fi

  if id "${username}" >/dev/null 2>&1; then
    echo "Это имя уже занято"
    continue
  fi

  break
done

adduser \
  --uid "${DEFAULT_UID}" \
  --shell /bin/bash \
  --gecos "" \
  --disabled-password \
  "${username}"

while true; do
  read -rsp "Новый пароль: " password1; echo
  read -rsp "Повторите пароль: " password2; echo
  if [ "${password1}" = "${password2}" ]; then
    echo "${username}:${password1}" | chpasswd
    break
  fi
  echo "Пароли не совпадают, попробуйте ещё раз."
done

configure_user_sudo "${username}"
write_wsl_conf "${username}"

echo
echo "Пользователь ${username} создан."
echo "Текущая сессия будет открыта уже от него."
echo

exec /bin/su - "${username}"