#!/bin/bash

echo "=============================="
echo "  DeployPilot Health Check"
echo "=============================="

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

check_service() {
  local service_name=$1
  local url=$2

  echo -n "Checking $service_name... "

  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" $url 2>/dev/null)

  if [ "$HTTP_CODE" == "200" ]; then
    echo -e "${GREEN}HEALTHY (HTTP $HTTP_CODE)${NC}"
    return 0
  else
    echo -e "${RED}UNHEALTHY (HTTP $HTTP_CODE)${NC}"
    return 1
  fi
}

FAILURES=0

echo ""
echo "--- Local Services ---"
check_service "User Service" "http://localhost:3001/health" || ((FAILURES++))
check_service "Order Service" "http://localhost:3002/health" || ((FAILURES++))

echo ""
echo "--- API Endpoints ---"
check_service "User Service API" "http://localhost:3001/api/users" || ((FAILURES++))
check_service "Order Service API" "http://localhost:3002/api/orders" || ((FAILURES++))

echo ""
echo "=============================="
if [ $FAILURES -eq 0 ]; then
  echo -e "${GREEN}All services are healthy!${NC}"
else
  echo -e "${RED}$FAILURES service(s) failed health check!${NC}"
  exit 1
fi