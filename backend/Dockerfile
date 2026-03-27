FROM gradle:8.5-jdk17 AS build
WORKDIR /app

COPY gradlew .
RUN apt-get update && apt-get install -y dos2unix && dos2unix gradlew && chmod +x gradlew
COPY gradle gradle
COPY build.gradle settings.gradle ./
RUN ./gradlew dependencies

COPY . .
RUN ./gradlew build -x test

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/build/libs/*-SNAPSHOT.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]