# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

The Vaadin "Addressbook" tutorial app (Java 8, Maven `war` packaging), repurposed as a CI/CD teaching sample
(group id `com.preethidevops.tutorial`). It's a single-page contact manager: a filterable grid of contacts on
the left, an edit form on the right, backed by an in-memory (non-persistent) service.

## Commands

Build and run (uses Jetty via the `jetty-maven-plugin`):
```
mvn jetty:run
```
Then open http://localhost:8080/.

Run all tests (Surefire, configured for parallel execution across 10 threads):
```
mvn test
```

Run a single test class:
```
mvn test -Dtest=TestGenericComparator
```

Run a single test method:
```
mvn test -Dtest=TestGenericComparator#someMethodName
```

Test discovery is non-standard: Surefire is configured to include `**/Test*.java`, `**/Test.java`, and
`**/TestCase.java` (i.e. classes whose name *starts* with `Test`, not the usual `*Test.java` suffix), and to
exclude `**/*Abstract*Test.java`. Only some of the `com.preethidevops.utilities` helpers currently have a
matching `Test*` class (e.g. `TestGenericComparator`, `TestHexAsciiConversion`, `TestLogger`) — others
(`StringUtilities`, `PropertyLoader`/`PropertyHelper`, `PrepareTargetMethod`, `CaseInsensitiveComparator`) do
not yet have tests.

Code coverage (JaCoCo agent runs during `test`, HTML report generated on `verify`):
```
mvn verify
# report at target/site/jacoco/index.html
```

Static analysis (PMD, Checkstyle, FindBugs) is wired up under the `metrics` Maven profile / `maven3` profile's
site reporting, not the default build. Rulesets live in `src/main/pmd/` (`ruleset_basics.xml`,
`ruleset_j2ee.xml`, `ruleset_security.xml`). Run via:
```
mvn site -Pmetrics
```

Package as a deployable WAR:
```
mvn package
# produces target/addressbook.war
```

## Architecture

- **UI layer** (`com.preethidevops.tutorial.addressbook`): `AddressbookUI` is the Vaadin `UI` entry point
  (`init()` wires up the filter/grid/button and builds the layout) and also hosts the `MyUIServlet`
  (`@WebServlet("/*")`) that boots it. `ContactForm` is a composed Vaadin component bound to a `Contact` bean
  via `BeanFieldGroup` (buffered, so edits only commit to the backend on Save). The UI reaches the backend
  service through `AddressbookUI.service`, accessed from `ContactForm` via `getUI().service`.
- **Backend layer** (`com.preethidevops.tutorial.addressbook.backend`): `Contact` is a mutable, `Serializable`/
  `Cloneable` DTO. `ContactService` is an in-memory, synchronized, singleton "fake DAO" (`createDemoService()`
  seeds 100 random contacts) — all reads/writes go through defensive clones (`BeanUtils.cloneBean`), so mutating
  a `Contact` returned from `findAll` does not affect stored state until `save()` is called. There is no real
  persistence; state resets on redeploy.
- **Shared utilities** (`com.preethidevops.utilities`, `com.preethidevops.helper`): standalone helpers
  (`StringUtilities`, `GenericComparator`, `CaseInsensitiveComparator`, `HexAsciiConvertor`, `PropertyLoader`/
  `PropertyHelper`, `PrepareTargetMethod`, `LoggerStackTraceUtil`, `GenericResourceBundle`) unrelated to the
  addressbook UI/backend — these exist mainly to give the CI pipeline something to unit-test and analyze (see
  the test-coverage note above; not all of them have tests yet).
- Logging uses `log4j` 1.2.9 via `slf4j-log4j12`.

## Infrastructure (`terraform/`)

A minimal Terraform config provisions a single AWS EC2 instance (Amazon Linux 2, default VPC/subnet) to run the
built WAR/jar, plus a security group opening SSH (22) and the app port (`var.app_port`, default 8080). Variables
(`region`, `instance_type`, `key_name`, `app_port`) are in `variables.tf`; the instance's `user_data` just
installs a Java 8 JRE, it does not deploy the app. A project skill `tf-plan` (`.claude/skills/tf-plan.md`) runs
`terraform init`/`validate`/`plan` and summarizes the result — use it before `terraform apply`.
