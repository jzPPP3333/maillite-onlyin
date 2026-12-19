.PHONY: all web build audit release test run seed-demo bump version-check doc-check release-notes-preview sync-formula desktop-icons desktop-test desktop-build desktop-dmg desktop-run

BINARY      := bin/maillite-onlyin
VERSION     ?= v1.3.17
LDFLAGS     := -s -w -X main.version=$(VERSION)

all: build

web:
	cd web && npm run build
	@touch internal/server/dist/.gitkeep

build: web
	@mkdir -p bin
	CGO_ENABLED=0 go build -trimpath -ldflags="$(LDFLAGS)" -o $(BINARY).tmp ./cmd/mailbox-hub
	@mv -f $(BINARY).tmp $(BINARY)
	@$(MAKE) audit

audit:
	@if strings $(BINARY) | grep -Eq "(translate\.google|api\.telegram\.org|api\.day\.app|net/smtp)"; then \
		echo "ERROR: $(BINARY) contains unexpected non-IMAP outbound symbols!" >&2; \
		exit 1; \
	fi
	@echo "==> [OK] CLEAN: $(BINARY) verified zero non-IMAP outbound symbols"

release: web
	@mkdir -p dist
	CGO_ENABLED=0 GOOS=darwin  GOARCH=arm64 go build -trimpath -ldflags="$(LDFLAGS)" -o dist/maillite-onlyin-darwin-arm64 ./cmd/mailbox-hub
	CGO_ENABLED=0 GOOS=darwin  GOARCH=amd64 go build -trimpath -ldflags="$(LDFLAGS)" -o dist/maillite-onlyin-darwin-amd64 ./cmd/mailbox-hub
	CGO_ENABLED=0 GOOS=linux   GOARCH=amd64 go build -trimpath -ldflags="$(LDFLAGS)" -o dist/maillite-onlyin-linux-amd64 ./cmd/mailbox-hub
	CGO_ENABLED=0 GOOS=linux   GOARCH=arm64 go build -trimpath -ldflags="$(LDFLAGS)" -o dist/maillite-onlyin-linux-arm64 ./cmd/mailbox-hub
	CGO_ENABLED=0 GOOS=windows GOARCH=amd64 go build -trimpath -ldflags="$(LDFLAGS)" -o dist/maillite-onlyin-windows-amd64.exe ./cmd/mailbox-hub

test:
	cd web && npm test
	go test -race -v ./cmd/... ./internal/...

run: build
	./$(BINARY) serve --open

seed-demo:
	@test -n "$(DATA_DIR)" || { echo "用法: make seed-demo DATA_DIR=/tmp/maillite-onlyin-demo [FORCE=1]"; exit 1; }
	@if [ ! -x ./$(BINARY) ]; then $(MAKE) build; fi
	@./$(BINARY) seed-demo --data-dir "$(DATA_DIR)" $(if $(FORCE),--force,)

bump:
	@if [ -z "$(V)" ]; then echo "Usage: make bump V=<patch|minor|major|vX.Y.Z>"; exit 1; fi
	./scripts/bump-version.sh "$(V)"

version-check:
	./scripts/bump-version.sh --check

doc-check:
	./scripts/check-doc-tone.sh

release-notes-preview:
	@tmp_notes="$$(mktemp -t maillite-onlyin-notes.XXXXXX)"; \
	trap 'if [ -d "$$HOME/.Trash" ]; then mv -f "$$tmp_notes" "$$HOME/.Trash/" 2>/dev/null || true; fi' EXIT INT TERM; \
	./scripts/extract-release-notes.sh "$(if $(V),$(V),$(VERSION))" > "$$tmp_notes"; \
	cat "$$tmp_notes"; \
	echo ""; \
	./scripts/check-doc-tone.sh "$$tmp_notes"

sync-formula:
	./scripts/bump-version.sh --sync-formula $(V)

desktop-icons:
	python3 ./scripts/generate-desktop-icons.py

desktop-test:
	cd desktop && go test -race -v ./...

desktop-build:
	sh ./scripts/build-desktop-macos.sh "$$(go env GOARCH)" "$(VERSION)"

desktop-dmg:
	sh ./scripts/build-desktop-macos.sh "$$(go env GOARCH)" "$(VERSION)" --dmg

desktop-run: desktop-build
	open desktop/dist/MailLite-OnlyIn.app
