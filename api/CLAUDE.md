# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Brazilian Jiu-Jitsu (BJJ) learning platform API built with Spring Boot 2.6.8 and Java 17. The API manages courses, modules, lessons (aulas), users, and provides features like video progress tracking, favorites, reactions, and Firebase-based authentication and notifications.

## Development Commands

### Build and Test
- `mvn clean install` - Clean build and install dependencies
- `mvn spring-boot:run` - Run the application locally
- `mvn test` - Run tests
- `./mvnw clean install` - Use Maven wrapper (cross-platform)

### Deployment
- `./build-and-deploy-to-droplets.sh` - Build and deploy to production servers
- `./git_commit_push_and_tag.sh <tag> "<commit-message>"` - Commit, push, and tag release

## Architecture Overview

### Package Structure
- `br.com.bjj` - Root package
  - `config/` - Configuration classes (Firebase, Security)
  - `dto/` - Data Transfer Objects
  - `models/` - JPA entities (Curso, Aula, Usuario, etc.)
  - `repositories/` - Spring Data JPA repositories
  - `rest/` - REST controllers organized by domain
  - `services/` - Business logic layer with domain separation
  - `security/` - Security configuration and utilities
  - `utils/` - Utility classes

### Key Domain Models
- `Usuario` - Users with Firebase authentication
- `Curso` - Courses containing modules and lessons
- `Modulo` - Course modules 
- `Aula` - Individual lessons/classes
- `RegistroVisualizacaoAula` - Lesson view tracking
- `RegistroConclusaoAula` - Lesson completion tracking
- `Favorito` - User favorites
- `ReacaoAula` - Lesson reactions/ratings

### REST API Structure
REST controllers are organized by domain under `rest/`:
- `cursos/` - Course management endpoints
- `aulas/` - Lesson-related endpoints  
- `usuarios/` - User management
- `favoritos/` - Favorites functionality
- `pesquisa/` - Search capabilities
- `destaques/` - Featured content
- `tokens/` - FCM token management
- `imagens/` - Image handling

### Service Layer Architecture
Services are organized by domain with clear separation:
- `cursos/` - Course business logic
- `aulas/` - Lesson management services
- `usuarios/` - User registration and management
- `favoritos/` - Favorites management
- `pesquisa/` - Search functionality
- `fcm/` - Firebase Cloud Messaging
- `agendados/` - Scheduled tasks for notifications

## Technology Stack

- **Framework**: Spring Boot 2.6.8
- **Language**: Java 17
- **Database**: PostgreSQL
- **Authentication**: Firebase Admin SDK
- **Notifications**: Firebase Cloud Messaging (FCM)
- **Build Tool**: Maven
- **Key Dependencies**: 
  - Spring Security
  - Spring Data JPA
  - Lombok
  - Gson
  - OkHttp

## Database Configuration

Uses PostgreSQL database with Hibernate auto-update DDL mode. Connection details are in `application.properties`.

## Firebase Integration

- Firebase Admin SDK for authentication and user management
- FCM for push notifications
- Configuration via `firebase-admin-private-key.json`
- Scheduled notification services for daily lesson reminders

## Security

- Custom security configuration with JWT token validation
- Firebase-based authentication
- User context management via `UsuarioAutenticado`
- Security utilities in `SecurityUtils`

## Scheduled Tasks

The application includes scheduled services for automated notifications:
- Daily notifications at 8 AM, 12 PM, and 7 PM
- Weekly Sunday notifications at 3 AM
- Lesson reminder system via `AulaDia` scheduling

## Development Notes

- Uses Lombok for reducing boilerplate code
- Gson for JSON processing
- Custom video transcript extraction utility (`VimeoTranscriptDownloader`)
- Actuator enabled for health monitoring
- Exception handling for Firebase operations