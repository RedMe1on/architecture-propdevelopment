#!/bin/bash

# Скрипт для создания четырех сервисов Nginx с соответствующими метками

echo "=== Создание сервисов с метками ==="

# 1. Front-end сервис
echo "Создание front-end-app..."
kubectl run front-end-app --image=nginx --labels="role=front-end" --expose --port=80

# 2. Back-end API сервис
echo "Создание back-end-api-app..."
kubectl run back-end-api-app --image=nginx --labels="role=back-end-api" --expose --port=80

# 3. Admin Front-end сервис
echo "Создание admin-front-end-app..."
kubectl run admin-front-end-app --image=nginx --labels="role=admin-front-end" --expose --port=80

# 4. Admin Back-end API сервис
echo "Создание admin-back-end-api-app..."
kubectl run admin-back-end-api-app --image=nginx --labels="role=admin-back-end-api" --expose --port=80

echo ""
echo "=== Проверка созданных ресурсов ==="
echo ""
echo "Поды:"
kubectl get pods -o wide

echo ""
echo "Сервисы:"
kubectl get svc

echo ""
echo "Метки подов:"
kubectl get pods --show-labels

echo ""
echo "=== Все сервисы успешно созданы ==="