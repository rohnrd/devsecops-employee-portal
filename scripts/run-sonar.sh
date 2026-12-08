#!/usr/bin/env bash
# run sonar; usage: scripts/run-sonar.sh (see RUN_APPLICATION.md)
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
need mvn
: "${SONAR_HOST_URL:?Set local SonarQube URL}"
: "${SONAR_TOKEN:?Set analysis token securely}"
mvn -B -f backend/pom.xml verify org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar -Dsonar.projectKey=devsecops-employee-portal -Dsonar.qualitygate.wait=true -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
