.PHONY: help setup build dev preview clean update deploy-s3 deploy-s3-dryrun deploy-invalidate deploy publish

# Local deployment overrides. Makefile.local is deliberately ignored by git;
# see Makefile.local.example.
-include Makefile.local

# Deploy target: S3_PATH is the folder under the shared www.saiko.cz bucket and
# MUST end with a slash. The page is served at https://www.saiko.cz/ai-benchmarks/.
S3_BUCKET        ?=
S3_PATH          ?=
AWS_PROFILE      ?=
CLOUDFRONT_DIST  ?=
PREVIEW_PORT     ?= 8093

# Where the numbers come from. The page is built from src/data/results.json,
# which is a verbatim copy of fixpoint's bench/results.json (written there by
# `make bench-readme`). `make update` refreshes the copy: from a local checkout
# when FIXPOINT_DIR is set and has the file, otherwise from GitHub.
FIXPOINT_DIR     ?=
RESULTS_URL      ?= https://raw.githubusercontent.com/dsaiko/fixpoint/main/bench/results.json
RESULTS          := src/data/results.json

help:
	@echo "AI models coding benchmarks (www.saiko.cz/ai-benchmarks) — targets:"
	@echo "  make setup              — npm install"
	@echo "  make update             — refresh $(RESULTS) from fixpoint (FIXPOINT_DIR or GitHub)"
	@echo "  make build              — astro build → dist/"
	@echo "  make dev                — astro dev server"
	@echo "  make preview            — serve dist/ at http://localhost:$(PREVIEW_PORT)"
	@echo "  make clean              — remove dist/"
	@echo ""
	@echo "  make deploy             — build + sync to s3://$(S3_BUCKET)/$(S3_PATH) + CloudFront invalidation"
	@echo "  make deploy-s3-dryrun   — show what the sync would change"
	@echo "  make publish            — update + deploy: what fixpoint's \`make bench-publish\` runs"
	@echo ""
	@echo "Live: https://www.saiko.cz/$(S3_PATH)"

node_modules: package.json
	npm install
setup: node_modules

# The copy is committed, so the repository always builds the page it last
# published, and a diff of the data file is the changelog of the standings.
update:
	@if [ -n "$(FIXPOINT_DIR)" ] && [ -f "$(FIXPOINT_DIR)/bench/results.json" ]; then \
		cp "$(FIXPOINT_DIR)/bench/results.json" $(RESULTS) && echo "→ $(RESULTS) from $(FIXPOINT_DIR)/bench/results.json"; \
	else \
		curl -fsSL "$(RESULTS_URL)" -o $(RESULTS).tmp && mv $(RESULTS).tmp $(RESULTS) && echo "→ $(RESULTS) from $(RESULTS_URL)"; \
	fi
	@python3 -c "import json,sys; d=json.load(open('$(RESULTS)')); print('  ', d['totals']['candidates'], 'candidates, measured', d['measured']['first'], '..', d['measured']['last'])"

build: node_modules
	npm run build
	@echo "→ dist/ contains:" && ls -1 dist/

dev: node_modules
	npm run dev

preview: build
	@echo "→ http://localhost:$(PREVIEW_PORT)/  (Ctrl-C to stop)"
	cd dist && python3 -m http.server $(PREVIEW_PORT)

clean:
	rm -rf dist

# --- deploy ----------------------------------------------------------------
# S3_PATH is checked on purpose: an empty value with --delete would wipe the
# root of the shared bucket (the whole of www.saiko.cz).
deploy-s3: build
	@test -n "$(AWS_PROFILE)" || { echo "AWS_PROFILE is not set — create Makefile.local"; exit 1; }
	@test -n "$(S3_BUCKET)"   || { echo "S3_BUCKET is not set — create Makefile.local"; exit 1; }
	@test -n "$(S3_PATH)"     || { echo "S3_PATH is not set — deploying to the bucket root would delete the whole site. Set ai-benchmarks/ in Makefile.local"; exit 1; }
	@echo "→ s3://$(S3_BUCKET)/$(S3_PATH)"
	aws s3 sync --profile $(AWS_PROFILE) ./dist/ s3://$(S3_BUCKET)/$(S3_PATH) --delete

deploy-s3-dryrun: build
	@test -n "$(AWS_PROFILE)" || { echo "AWS_PROFILE is not set — create Makefile.local"; exit 1; }
	@test -n "$(S3_BUCKET)"   || { echo "S3_BUCKET is not set — create Makefile.local"; exit 1; }
	@test -n "$(S3_PATH)"     || { echo "S3_PATH is not set — create Makefile.local"; exit 1; }
	aws s3 sync --profile $(AWS_PROFILE) ./dist/ s3://$(S3_BUCKET)/$(S3_PATH) --delete --dryrun

deploy-invalidate:
	@test -n "$(AWS_PROFILE)"     || { echo "AWS_PROFILE is not set — create Makefile.local"; exit 1; }
	@test -n "$(CLOUDFRONT_DIST)" || { echo "CLOUDFRONT_DIST is not set — create Makefile.local"; exit 1; }
	@test -n "$(S3_PATH)"         || { echo "S3_PATH is not set — create Makefile.local"; exit 1; }
	@echo "→ invalidating /$(S3_PATH)*"
	aws cloudfront create-invalidation \
		--profile $(AWS_PROFILE) \
		--distribution-id $(CLOUDFRONT_DIST) \
		--paths "/$(S3_PATH)*"

deploy: deploy-s3 deploy-invalidate

publish: update deploy
