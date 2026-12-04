FROM tomcat:10.1-jdk17
RUN rm -rf /usr/local/tomcat/webapps/*
COPY ClientePrivada-1.0.war /usr/local/tomcat/webapps/ROOT.war
