export GOMAXPROCS := 2
sample := testdata/sample-service
.PHONY: build test lint fmt run e2e check
build:
	cd $(sample) && go build -o /dev/null .
check:
	bash scripts/check.sh
lint: check
	actionlint .github/workflows/*.yml examples/*.yml
	cd $(sample) && test -z "$$(gofmt -l .)" && go vet ./...
test:
	bash scripts/fixtures.sh
	cd $(sample) && bash ../../scripts/test-go.sh
fmt:
	gofmt -w $(sample)/*.go
run:
	cd $(sample) && go run .
e2e:
	bash scripts/fixtures.sh full
