FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

FROM tomcat:10.1-jdk17
RUN rm -rf /usr/local/tomcat/webapps/*
RUN sed -i 's/<\/Host>/<Valve className="org.apache.catalina.valves.RemoteIpValve" protocolHeader="X-Forwarded-Proto" \/><\/Host>/' /usr/local/tomcat/conf/server.xml
COPY --from=build /app/target/ClientePrivada-1.0.war /usr/local/tomcat/webapps/ROOT.war
