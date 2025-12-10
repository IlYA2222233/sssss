#!/bin/bash
# Минимальный установщик WireGuard

# Установка
apt update && apt install -y wireguard

# Ключи
wg genkey | tee /etc/wireguard/private.key | wg pubkey > /etc/wireguard/public.key

# Конфиг сервера
cat > /etc/wireguard/wg0.conf << 'EOF'
[Interface]
Address = 10.8.0.1/24
ListenPort = 51820
PrivateKey = <IYYwdUv/ffsMGggnzScZTsMW6IUz77G4+bvLewPOWQ=>
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
EOF

# Замена ключа
sed -i "s|<IYYwdUv/ffsMGggnzScZTsMW6IUz77G4+bvLewPOWQ=>|$(cat /etc/wireguard/private.key)|" /etc/wireguard/wg0.conf

# Запуск
systemctl enable --now wg-quick@wg0

echo "WireGuard установлен!"
echo "Порт: 51820"
echo "Сеть: 10.8.0.0/24"
