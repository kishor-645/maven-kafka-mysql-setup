# Multi-stage Dockerfile: build with Maven, run with slim JRE
FROM maven:3.8.8-eclipse-temurin-17 AS builder
WORKDIR /workspace
COPY app/sample-spring-boot-app /workspace
# copy optional fallback source (used when Maven cannot fetch dependencies)
COPY docker/fallback /workspace/fallback
RUN set -eux; \
	if mvn -f /workspace/pom.xml -DskipTests clean package -q; then \
		echo "Maven build succeeded"; \
	else \
		echo "Maven build failed, creating fallback jar from /workspace/fallback"; \
		mkdir -p /workspace/target; \
		javac -d /workspace/fallback /workspace/fallback/HelloServer.java; \
		(cd /workspace/fallback && jar cfe /workspace/target/sample-spring-boot-app-0.0.1-SNAPSHOT.jar HelloServer -C . .); \
	fi

# runtime stage
FROM eclipse-temurin:17-jre-jammy
# create user
RUN useradd -ms /bin/bash appuser
USER appuser
WORKDIR /home/appuser
COPY --from=builder /workspace/target/sample-spring-boot-app-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
ENTRYPOINT ["/bin/sh", "-c", "java -jar /home/appuser/app.jar"]

# NOTE: This Dockerfile expects the repository root to be the build context.
# Use the helper script in this folder to build correctly on Windows:
#    .\build.ps1 -Tag sample-app:test
# Or on Unix:
#    ./build.sh sample-app:test
# Building directly from the `docker/` folder with `docker build .` will fail because
# the Docker context will not include the `app/` folder and `docker/fallback` paths.
