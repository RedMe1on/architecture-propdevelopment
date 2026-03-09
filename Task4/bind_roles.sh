#!/bin/bash

# Скрипт для создания привязок пользователей к ролям в Minikube

set -e

echo "=== Связывание пользователей с ролями в Minikube ==="

# 1. Привязка разработчика alice к роли developer в namespace development
echo "Создание привязки для alice-developer..."
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: alice-developer-binding
  namespace: development
subjects:
- kind: User
  name: alice-developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: developer
  apiGroup: rbac.authorization.k8s.io
EOF

# 2. Привязка аудитора bob к clusterrole security-auditor
echo "Создание привязки для bob-auditor..."
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: bob-auditor-binding
subjects:
- kind: User
  name: bob-auditor
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: security-auditor
  apiGroup: rbac.authorization.k8s.io
EOF

# 3. Привязка администратора БД carol к роли database-operator в namespace database
echo "Создание привязки для carol-dbadmin..."
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: carol-dbadmin-binding
  namespace: database
subjects:
- kind: User
  name: carol-dbadmin
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: database-operator
  apiGroup: rbac.authorization.k8s.io
EOF

# 4. Привязка администратора namespace (пример для пользователя, если бы он был)
echo "Создание привязки для namespace-admin (пример)..."
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: eve-nsadmin-binding
subjects:
- kind: User
  name: eve-nsadmin
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: namespace-admin
  apiGroup: rbac.authorization.k8s.io
EOF

# 5. Привязка viewer для группы менеджеров
echo "Создание привязки для группы managers..."
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: managers-viewer-binding
subjects:
- kind: Group
  name: managers
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: viewer
  apiGroup: rbac.authorization.k8s.io
EOF

echo ""
echo "=== Все привязки успешно созданы в Minikube ==="
echo ""
echo "Проверка привязок RoleBinding:"
echo "-----------------------------------"
kubectl get rolebindings --all-namespaces | grep -E 'alice|carol'

echo ""
echo "Проверка привязок ClusterRoleBinding:"
echo "-----------------------------------"
kubectl get clusterrolebindings | grep -E 'bob|managers|eve'

echo ""
echo "=== Тестирование доступа пользователей ==="
echo "-----------------------------------"
echo "Тест 1: Разработчик alice создает под в namespace development"
echo "Команда: kubectl --user=alice-developer --namespace=development run nginx --image=nginx --restart=Never"
echo ""
echo "Тест 2: Аудитор bob просматривает поды во всех namespace"
echo "Команда: kubectl --user=bob-auditor get pods --all-namespaces"
echo ""
echo "Тест 3: Аудитор bob пытается создать под (должно быть отказано)"
echo "Команда: kubectl --user=bob-auditor --namespace=development run test --image=nginx"
echo ""
echo "Тест 4: Администратор БД carol проверяет statefulsets в namespace database"
echo "Команда: kubectl --user=carol-dbadmin --namespace=database get statefulsets"
echo ""
echo "Тест 5: Менеджер dave (группа managers) просматривает ресурсы"
echo "Команда: kubectl --user=dave-manager --namespace=development get pods"
echo ""

# Создаем тестовый под для проверки (от имени администратора)
echo "Создание тестового пода для проверки..."
kubectl --namespace=development run test-pod --image=nginx --restart=Never --wait=false 2>/dev/null || true

echo ""
echo "Для интерактивной проверки выполните:"
echo "kubectl auth can-i list pods --as=alice-developer --namespace=development"
echo "kubectl auth can-i create pods --as=bob-auditor --namespace=development"