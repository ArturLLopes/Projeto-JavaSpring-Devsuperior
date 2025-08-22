# Etapa 1: Build da aplicação
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copiar pom.xml e baixar dependências
COPY pom.xml .
COPY mvnw .
COPY .mvn .mvn

# Dar permissão ao mvnw
RUN chmod +x mvnw

# Baixar dependências (cache eficiente)
RUN ./mvnw dependency:go-offline -B

# Copiar o código fonte
COPY src src

# Build do projeto sem rodar testes
RUN ./mvnw clean package -DskipTests

# Etapa 2: Runtime da aplicação
FROM eclipse-temurin:21-jdk

WORKDIR /app

# Copiar o .jar gerado na etapa anterior
COPY --from=build /app/target/*.jar app.jar

# Porta padrão do Spring Boot
EXPOSE 8080

# Comando de inicialização
ENTRYPOINT ["java","-jar","app.jar"]
