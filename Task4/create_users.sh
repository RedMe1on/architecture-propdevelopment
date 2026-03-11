#!/bin/bash

# Скрипт для создания пользователей Kubernetes в Minikube

set -e  # Прерывать выполнение при ошибке

echo "=== Создание пользователей для Kubernetes (Minikube) ==="

# Функция для создания пользователя
create_user() {
    local USERNAME=$1
    local GROUP=$2
    
    echo "Создание пользователя: $USERNAME (группа: $GROUP)"
    
    # 1. Создаем закрытый ключ
    openssl genrsa -out ${USERNAME}.key 2048
    
    # 2. Создаем запрос на подпись сертификата (CSR)
    openssl req -new -key ${USERNAME}.key -out ${USERNAME}.csr -subj "/CN=${USERNAME}/O=${GROUP}"
    
    # 3. Подписываем сертификат через Minikube CA
    openssl x509 -req -in ${USERNAME}.csr -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key -CAcreateserial -out ${USERNAME}.crt -days 365
    
    # 4. Настраиваем контекст для пользователя в kubeconfig
    kubectl config set-credentials ${USERNAME} --client-certificate=${USERNAME}.crt --client-key=${USERNAME}.key
    
    echo "Пользователь $USERNAME создан успешно"
    echo "-----------------------------------"
}

# Создаем временную директорию для сертификатов
mkdir -p certs
cd certs

# Проверяем наличие Minikube CA
if [ ! -f ~/.minikube/ca.crt ]; then
    echo "Ошибка: Minikube CA не найден. Убедитесь, что Minikube запущен."
    echo "Запустите: minikube start"
    exit 1
fi

# Создаем пользователей
create_user "alice-developer" "developers"
create_user "bob-auditor" "auditors"
create_user "carol-dbadmin" "db-admins"

# Создаем дополнительного пользователя для менеджера
create_user "dave-manager" "managers"

echo "=== Все пользователи созданы ==="
echo "Список созданных файлов в директории certs:"
ls -la *.key *.crt *.csr

# Возвращаемся в исходную директорию
cd ..

echo ""
echo "Для проверки пользователей выполните:"
echo "kubectl config get-users"
echo ""
echo "Для переключения на пользователя:"
echo "kubectl config set-context dev-context --cluster=minikube --user=alice-developer"
echo ""
echo "Для проверки контекстов:"
echo "kubectl config get-contexts"