infra := env_var('HOME') / "ai-review-ci"

[private]
test-commit:
    just -f {{infra}}/justfiles/docs-and-configs.just -d . test-commit

[private]
test-push:
    just -f {{infra}}/justfiles/docs-and-configs.just -d . test-push

[private]
test-ci:
    just -f {{infra}}/justfiles/docs-and-configs.just -d . test-ci
