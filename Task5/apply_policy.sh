#!/bin/bash

# Скрипт для применения сетевой политики и тестирования connectivity

set -e

echo "=== Применение сетевой политики ==="
kubectl apply -f task5.yaml

echo ""
echo "=== Текущие сетевые политики ==="
kubectl get networkpolicy

echo ""
echo "=== Ожидание запуска всех подов ==="
kubectl wait --for=condition=ready pod --all --timeout=60s


echo "=== ТЕСТИРОВАНИЕ ИЗОЛЯЦИИ СЕТЕВЫХ ГРУПП (WSL2-Safe Version) ==="
echo ""

# Функция для тестирования connectivity
test_connectivity() {
    local FROM_ROLE=$1      # Метка роли (например, front-end)
    local TO_SERVICE=$2     # Имя сервиса-цели
    local EXPECTATION=$3    # allowed или blocked
    
    echo "Тест: [под с ролью $FROM_ROLE] → $TO_SERVICE"
    
    # Создаем временный под с нужной меткой, чтобы NetworkPolicy его пропустила
    # Используем --labels, чтобы имитировать реальный под из группы
    local RESULT=$(kubectl run "test-$(date +%s)" \
        --image=alpine --labels="role=$FROM_ROLE" --restart=Never --rm -i -- \
        sh -c "wget -qO- --timeout=2 http://$TO_SERVICE 2>/dev/null || echo 'TIMEOUT/REJECTED'")
    
    if [[ "$RESULT" == *"Welcome to nginx"* ]]; then
        echo "  ✅ УСПЕХ: Соединение установлено"
        if [[ "$EXPECTATION" == "allowed" ]]; then
            echo "  ✓ Ожидаемо (разрешено)"
        else
            echo "  ⚠️ ОШИБКА! Должно быть заблокировано"
        fi
    else
        echo "  ❌ БЛОКИРОВКА: $RESULT"
        if [[ "$EXPECTATION" == "blocked" ]]; then
            echo "  ✓ Ожидаемо (заблокировано)"
        else
            echo "  ⚠️ ОШИБКА! Должно быть разрешено"
        fi
    fi
    echo ""
}

# Тесты внутри Группы 1
echo "--- ТЕСТЫ ГРУППЫ 1 (front-end ↔ back-end-api) ---"
test_connectivity "front-end" "back-end-api-app" "allowed"
test_connectivity "back-end-api" "front-end-app" "allowed"

# Тесты внутри Группы 2
echo "--- ТЕСТЫ ГРУППЫ 2 (admin-front-end ↔ admin-back-end-api) ---"
test_connectivity "admin-front-end" "admin-back-end-api-app" "allowed"
test_connectivity "admin-back-end-api" "admin-front-end-app" "allowed"

# Тесты между группами
echo "--- ТЕСТЫ МЕЖДУ ГРУППАМИ (должны быть заблокированы) ---"
test_connectivity "front-end" "admin-front-end-app" "blocked"
test_connectivity "front-end" "admin-back-end-api-app" "blocked"
test_connectivity "admin-front-end" "front-end-app" "blocked"
test_connectivity "admin-back-end-api" "back-end-api-app" "blocked"

test_connectivity "test" "back-end-api-app" "blocked"

echo "=== ТЕСТИРОВАНИЕ ЗАВЕРШЕНО ==="
# Интерактивное тестирование
echo ""
echo "Для интерактивного тестирования выполните:"
echo "kubectl run test-\$RANDOM --rm -i -t --image=alpine -- sh"
echo ""
echo "Внутри пода выполните:"
echo "wget -qO- --timeout=2 http://front-end-app"
echo "wget -qO- --timeout=2 http://back-end-api-app"
echo "wget -qO- --timeout=2 http://admin-front-end-app"
echo "wget -qO- --timeout=2 http://admin-back-end-api-app"