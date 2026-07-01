# Build stage: compile the WAR with Maven/JDK 8
FROM maven:3.8.6-openjdk-8 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -B package -DskipTests

# Runtime stage: serve the WAR with Jetty
FROM jetty:9.4-jre8
COPY --from=build /app/target/addressbook.war /var/lib/jetty/webapps/ROOT.war
EXPOSE 8080
