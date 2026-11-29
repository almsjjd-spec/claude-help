#!/usr/bin/env bash
# Runs once per boot, before the login screen starts.
# Generates the English locale and creates the passwordless "liveuser".
set -u

if ! locale -a 2>/dev/null | grep -qiE '^en_US\.utf-?8$'; then
    locale-gen >/dev/null 2>&1 || true
fi

if ! id liveuser >/dev/null 2>&1; then
    groups=""
    for g in wheel audio video storage optical input lp scanner; do
        if getent group "$g" >/dev/null 2>&1; then
            groups="${groups:+$groups,}$g"
        fi
    done
    if [ -n "$groups" ]; then
        useradd -m -s /bin/bash -G "$groups" liveuser
    else
        useradd -m -s /bin/bash liveuser
    fi
    passwd -d liveuser >/dev/null 2>&1 || true
fi

# Live session only: let the live user use sudo without a password.
install -d -m 750 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/10-tackintosh-live
chmod 440 /etc/sudoers.d/10-tackintosh-live
