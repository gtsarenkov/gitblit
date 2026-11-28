# Modern build instruction

The current work is intended to migrate Ant/Moxie build into Gradle. Neither Ant/Moxie is good choice for build system of modern application.

## Adopted Technologies
- JDK 21
- Gradle 8.x
- Forked Ant/Moxie 0.10.0 can be used to run build before full build support with Gradle.

## Build
A temporary improvement for Ant/Moxie is made in the [forked Moxie repository](https://github.com/gtsarenkov/moxie) to support compilation with JDK 21.
Build and install "moxie" from forked repository modernized for JDK 21. Install "moxie+ant" from `<moxie-sources-root>\moxie+ant\build\target\moxie+ant-0.10.1-SNAPSHOT.zip` into dedicated folder.
Then build gitblit with "moxie":

```
set JDK_JAVA_OPTIONS=""--add-opens=java.base/java.lang=ALL-UNNAMED"" ""--add-opens=java.base/java.net=ALL-UNNAMED"" ""--add-opens=java.base/jdk.internal.loader=ALL-UNNAMED""
<moxie-0.10.1-SNAPSHOT>\bin\moxie.bat buildAll >build-ant-buildAll.log 2>&1
```

## Gradle

By default, dependencies use Maven Central and plugins use the Gradle Plugin Portal. Existing local Maven and Moxie repositories remain available.

To use the optional Nexus cache, copy `nexus.properties.example` to `nexus.properties` in the project root. This local file is ignored by Git. Set its base URL as follows:

```properties
nexusUrl=http://172.16.0.104:8085
```

Remove the local file or leave `nexusUrl` empty to use public repositories. Configuration precedence is `-PnexusUrl`, then the `NEXUS_URL` environment variable, then `nexus.properties`. An empty Gradle property disables Nexus even if the environment or local file enables it. Both the main build and the included class-dependencies build read the same local file. Nexus must expose `repository/maven-public/` and `repository/gradle-plugins/`.

## Gitblit GO distributions

- On Windows, run `.\gradlew.bat :distZip` to build `gitblit-<version>.zip`.
  Extract it and run `gitblit.cmd` from the versioned directory using JDK 21.
- For Linux, run `./gradlew :linuxDistTar` or `.\gradlew.bat :linuxDistTar` on Windows to build
  `gitblit-<version>.tar.gz`. Extract it with `tar -xzf` and run `./gitblit.sh`
  from the versioned directory using JDK 21.

Both archives are written to `build-gradled/distributions/` and include `gitblit.jar`,
`ext/`, default configuration in `data/`, and platform-specific scripts.
The `docs/` directory contains the Markdown sources and site assets.
The [Gitblit GO setup guide](https://www.gitblit.com/setup_go.html) is available online.

## SBOM and dependency scan

Run `./gradlew securityCheck` to generate a CycloneDX SBOM for Gitblit's Gradle runtime dependencies and scan for known vulnerabilities with OWASP Dependency-Check. On Windows, use `.\gradlew.bat securityCheck`.

- `./gradlew :cyclonedxDirectBom` generates `build-gradled/reports/sbom/gitblit-bom.json`.
- `./gradlew dependencyCheckAnalyze` writes HTML and JSON reports to `build-gradled/reports/dependency-check/` and fails if a finding has a CVSS score of 7.0 or higher.

Set the `NVD_API_KEY` environment variable before scanning. Dependency-Check 13.0.0 has a known issue refreshing the NVD database without a valid key. The SBOM covers Maven dependencies resolved by Gradle. Dependency-Check also examines supported files in its default scan directories, including `src/main/resources`. [Dependency-Check issue #8715](https://github.com/dependency-check/DependencyCheck/issues/8715)
