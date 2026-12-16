# ---------- Einstellungen ----------
IMAGE ?= ghcr.io/saskiate/notenkompass-backend
TAG   ?= $(shell git rev-parse --short HEAD)
SSH   = ssh -o StrictHostKeyChecking=accept-new
SCP   = scp -o StrictHostKeyChecking=accept-new

.PHONY: install-frontend test test-backend test-frontend lint lint-backend lint-frontend \
        image push deploy-backend build-frontend clean

# ---------- Schritt 1: Pruefen ----------
install-frontend:
	cd frontend && npm ci

test: test-backend test-frontend

test-backend:
	cd backend && sh ./mvnw -B test

test-frontend: install-frontend
	cd frontend && npx ng test --watch=false

lint: lint-backend lint-frontend

lint-backend:
	cd backend && sh ./mvnw -B compile checkstyle:check pmd:check spotbugs:check

lint-frontend: install-frontend
	cd frontend && npm run lint

# ---------- Schritt 2: Verpacken ----------
image:
	docker build -t $(IMAGE):$(TAG) backend

push:
	docker push $(IMAGE):$(TAG)

# ---------- Schritt 3: Ausliefern ----------
deploy-backend:
	$(SSH) $(SSH_USER)@$(SSH_HOST) "mkdir -p notenkompass"
	$(SCP) deploy/compose.yaml $(SSH_USER)@$(SSH_HOST):notenkompass/compose.yaml
	$(SSH) $(SSH_USER)@$(SSH_HOST) "cd notenkompass && TAG=$(TAG) docker compose pull && TAG=$(TAG) docker compose up -d"

build-frontend: install-frontend
	cd frontend && npx ng build --base-href /Notenkompass/
	cp frontend/dist/frontend/browser/index.html frontend/dist/frontend/browser/404.html

# ---------- Aufraeumen ----------
clean:
	cd backend && sh ./mvnw -B clean
	rm -rf frontend/dist
