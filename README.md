# Enforcing Code Quality

<!-- TOC -->

- [Enforcing Code Quality](#enforcing-code-quality)
  - [YAML Linting](#yaml-linting)
  - [Pylint for python linting](#pylint-for-python-linting)
  - [Ruff for python linting and quick fixing](#ruff-for-python-linting-and-quick-fixing)
    - [Pylint vs. Ruff: Side-by-Side Comparison](#pylint-vs-ruff-side-by-side-comparison)
      - [1. Performance and Speed](#1-performance-and-speed)
      - [2. Consolidation](#2-consolidation)
      - [3. Deep Analysis](#3-deep-analysis)
    - [Pylint vs. Ruff vs. Black: Side-by-Side Comparison](#pylint-vs-ruff-vs-black-side-by-side-comparison)
      - [1. The Core Differences](#1-the-core-differences)
      - [2. The Relationship Between Black and Ruff](#2-the-relationship-between-black-and-ruff)
      - [3. How to Choose Your Tool Stack](#3-how-to-choose-your-tool-stack)
      - [Stack A: The Modern One-Stop-Shop (Highly Recommended)](#stack-a-the-modern-one-stop-shop-highly-recommended)
      - [Stack B: The Classic Duo](#stack-b-the-classic-duo)
  - [Markdown Linting](#markdown-linting)
  - [SQL Linting](#sql-linting)
  - [pre-commit hooks](#pre-commit-hooks)

<!-- /TOC -->

## YAML Linting

- YAML linting with [custom configuration](https://yamllint.readthedocs.io/en/stable/configuration.html) for `.yamllint`

```bash
# check which files will be linted by default
yamllint --list-files .

# lint a specific file
yamllint my_file.yml

# OR
yamllint .
```

## [Pylint for python linting](https://pylint.readthedocs.io/en/latest/)

```bash
# lint a specific file
pylint my_file.py

# lint all Python files in the current directory
pylint .

# lint with a custom configuration file
pylint --rcfile=.pylintrc my_file.py
```

## [Ruff for python linting and quick fixing](https://docs.astral.sh/ruff/)

```bash
# lint all Python files in the current directory
ruff check .

# let the linter fix your code
ruff check --fix .

# apply formatting rules to all Python files in the current directory
ruff format .
```

### Pylint vs. Ruff: Side-by-Side Comparison

This document provides a detailed comparison between Pylint and Ruff to help you decide which tool (or combination) fits your workflow.

| Feature               | Ruff                              | Pylint                        |
|:----------------------|:----------------------------------|:------------------------------|
| Language              | Rust (Compiled)                   | Python (Interpreted)          |
| Performance           | Extremely Fast (ms)               | Slow (Seconds/Minutes)        |
| Primary Use Case      | All-in-one linter & formatter     | Deep semantic analysis        |
| Rule Implementation   | Re-implements Flake8, isort, etc. | Original custom rules         |
| Formatting            | Built-in (Black-compatible)       | None (linting only)           |
| Import Sorting        | Built-in (isort-compatible)       | None (linting only)           |
| Auto-fix Capabilities | Extensive (one-click fixes)       | Very limited                  |
| Type Inference        | Basic                             | Advanced                      |
| Configuration         | pyproject.toml (primary)          | .pylintrc or pyproject.toml   |
| Core Philosophy       | Speed and consolidation           | Depth and logical correctness |

---

#### 1. Performance and Speed

> Ruff is written in Rust, which allows it to process files nearly instantaneously. On massive codebases, Ruff can be 100x faster than Pylint. Pylint's slowness comes from its deep traversal of the Python Abstract Syntax Tree (AST) and its interpreted nature.

#### 2. Consolidation

> Ruff is designed to replace over 30 different Python tools (Flake8, isort, Black, pydocstyle, etc.). Pylint focuses strictly on linting and does not attempt to format code or sort imports.

#### 3. Deep Analysis

> Pylint is still superior for catching 'code smells' that require understanding the relationship between different modules or classes. It can detect issues like 'method hidden by instance attribute' or 'too many arguments' more reliably than Ruff's static pattern matching.

### Pylint vs. Ruff vs. Black: Side-by-Side Comparison

To understand how `Black` fits into this picture, the most important thing to know is that `Black is *not* a linter—it is strictly an "uncompromising" code formatter.`

> While Pylint and Ruff look at your code to find bugs, logical errors, or bad habits, Black only cares about what your code looks like (whitespace, line wraps, quotes, and commas). It rewrites your code automatically.

The relationship between `Black`, `Ruff`, and `Pylint` breaks down into three distinct philosophies:

#### 1. The Core Differences

| Feature | `Black` | `Ruff` | `Pylint` |
| --- | --- | --- | --- |
| `Primary Category` | `Formatter` | `Linter & Formatter` | `Linter` |
| `What it does` | Re-styles your text layout. | Catches bugs, logical errors, styles, and formats. | Catches deep structural and logical code smells. |
| `How it treats code` | It doesn't care if a variable is unused; it just makes sure the spacing is pretty. | It tells you the variable is unused, fixes your syntax, and formats the spacing. | It analyzes how that variable affects your logic and object hierarchy. |
| `Configuration` | `None` (by design). "Uncompromising" style. | High (via `pyproject.toml`). | Very high (via `.pylintrc`). |
| `Speed` | Moderate (Written in Python) | ⚡ `Instant` (Written in Rust) | 🐢 `Slow` (Written in Python) |

---

#### 2. The Relationship Between Black and Ruff

Ruff actually includes a built-in command (`ruff format`) that was explicitly designed to be a `drop-in replacement for Black`.

- `The Output:` `ruff format` mimics Black’s exact style guide. If you run Ruff's formatter over a project already styled with Black, `99.9% of the code will look identical`.
- `The Speed:` Because Ruff is written in Rust, its formatting tool is roughly `10x to 100x faster` than Black. On a massive codebase where Black takes minutes to format everything, Ruff finishes in milliseconds.
- `Consolidation:` Before Ruff, you had to use Black (for formatting) + Flake8 (for linting) + isort (for sorting imports). Ruff replaces all three of them in a single tool.

---

#### 3. How to Choose Your Tool Stack

> Because of how these tools overlap, you should never run all three fully enabled at the same time, or they will fight over your code layout. Instead, most setups fall into one of two stacks:

#### Stack A: The Modern One-Stop-Shop (Highly Recommended)

> You drop Black entirely and let Ruff handle everything except deep logic analysis.

- `Ruff` (`ruff check --fix` and `ruff format`): Handles all linting, import sorting, and code formatting instantly.
- `Pylint` (Optional): Kept strictly in your CI/CD pipeline to catch deep logic/architectural smells that Ruff skips.

#### Stack B: The Classic Duo

> You prefer the official Python Foundation-backed formatter but want Ruff's speed for catching syntax bugs.

- `Black`: Handles formatting.
- `Ruff` (`ruff check`): Handles linting only (with formatting rules disabled so it doesn't conflict with Black).
- `Pylint`: Left out, or used only for deep CI scanning.

---

## Markdown Linting

- markdownlint rules have been defined in `.markdownlint.yaml` and are enforced via `pymarkdownlint` pre-commit hooks

## SQL Linting

To see if your SQL is compliant to the defined `mysql` standard, you can run the following commands

```bash
# lint a specific file
sqlfluff lint path/to/file.sql

# lint a file directory
sqlfluff lint directory/of/sql/files

# let the linter fix your code
sqlfluff fix folder/file.sql

# lint with a specific dialect
 sqlfluff lint --dialect ansi path/to/file.sql
 sqlfluff fix --dialect ansi path/to/file.sql

## available dialects include:
# ansi, athena, bigquery, clickhouse, databricks, db2, doris, duckdb, exasol, flink, greenplum, hive, impala, mariadb, materialize, mysql, oracle, postgres, redshift, snowflake, soql, sparksql, sqlite, starrocks, teradata, trino, tsql, vertica
```

## [pre-commit hooks](https://github.com/pre-commit/pre-commit-hooks)

Pre-commit have been set up in this repo to check and fix for:

- missing lines at the end
- trailing whitespaces
- violations of sql standards
- errors in yaml syntax

Hence, when working with the repo, make sure you've got the pre-commit installed so that they run upon your every commit

```bash
# install the githook scripts
pre-commit install

# run against all existing files
pre-commit run --all-files

# run against all markdown files in the docs folder
pre-commit run markdownlint --files $(git ls-files 'docs/`/*.md')
```
