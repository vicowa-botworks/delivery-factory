# delivery-factory — the delivery harness. There is no application to build
# here; the product of this repository is the factory itself, so `verify` is
# the whole gate. Extracted from parental-lockout at 2adea1bab529 (H-0406);
# the product's build, package and install targets stayed with the product.

.PHONY: verify selftest check-close-verb check-decisions check-shell check-denies check-phases

.PHONY: verify
verify:
	bash scripts/sweep-stale-fixtures.sh
	bash -n factory/*.sh
	python3 scripts/check-close-verb.py --self-test
	python3 scripts/check-decisions.py
	python3 scripts/check-decisions.py --self-test
	python3 scripts/merge-decisions.py --self-test
	bash scripts/check-shell.sh
	bash scripts/check-commit-verbs.sh
	python3 scripts/check-denies.py --self-test
	python3 scripts/check-denies.py
	bash scripts/check-phases.sh
	bash factory/selftest.sh

# The pieces individually, for a fast loop before the full gate.
selftest:
	bash factory/selftest.sh

check-close-verb:
	python3 scripts/check-close-verb.py --self-test

check-decisions:
	python3 scripts/check-decisions.py
	python3 scripts/check-decisions.py --self-test
	python3 scripts/merge-decisions.py --self-test

check-shell:
	bash scripts/check-shell.sh

# The same skip-when-absent contract as check-shell, and the same reason: CI has no opencode, and a
# gate that fails on a fresh clone is a gate people route around. `CHECK_DENIES_REQUIRED=1` is how a
# box that does have it says the skip is not acceptable there. Carried into `verify` with the #56
# port, so the witness this config's own header named is a gate and not a hope.
check-denies:
	python3 scripts/check-denies.py --self-test
	python3 scripts/check-denies.py

# The phase-marker round trip (#148): the fast-loop twin of selftest leg 608, carried into verify
# beside the other script checks. The full legs run inside `make selftest`; this answers before the
# 30k-line suite does.
check-phases:
	bash scripts/check-phases.sh
