FROM gradle:8-jdk17 AS build
COPY --chown=gradle:gradle . /home/gradle/project/
WORKDIR /home/gradle/project
RUN sed -i 's/\r$//' gradlew && sh gradlew --no-daemon bootJar

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
RUN addgroup -S -g 1001 app && adduser -S -u 1001 -G app app
COPY --from=build /home/gradle/project/build/libs/shoplite.jar /app/shoplite.jar
USER 1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
