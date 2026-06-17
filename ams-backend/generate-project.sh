#!/bin/bash
set -e

PROJECT_NAME="ams-backend"
PACKAGE_DIR="src/main/java/com/ecr/ams"
RESOURCES_DIR="src/main/resources"

echo "========================================="
echo " Generating AMS Project Structure"
echo "========================================="

mkdir -p $PROJECT_NAME
cd $PROJECT_NAME

# 1. Generate pom.xml
cat << 'EOF' > pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.0</version>
        <relativePath/>
    </parent>
    <groupId>com.ecr</groupId>
    <artifactId>ams-backend</artifactId>
    <version>1.0.0</version>
    <name>ams-backend</name>
    <description>Asset Management System for East Coast Railway</description>
    <properties>
        <java.version>17</java.version>
        <mapstruct.version>1.5.5.Final</mapstruct.version>
    </properties>
    <dependencies>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-data-jpa</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-security</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-validation</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-data-redis</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-mail</artifactId></dependency>
        <dependency><groupId>org.flywaydb</groupId><artifactId>flyway-core</artifactId></dependency>
        <dependency><groupId>org.flywaydb</groupId><artifactId>flyway-mysql</artifactId></dependency>
        <dependency><groupId>com.mysql</groupId><artifactId>mysql-connector-j</artifactId><scope>runtime</scope></dependency>
        <dependency><groupId>org.projectlombok</groupId><artifactId>lombok</artifactId><optional>true</optional></dependency>
        <dependency><groupId>org.mapstruct</groupId><artifactId>mapstruct</artifactId><version>${mapstruct.version}</version></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-api</artifactId><version>0.11.5</version></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-impl</artifactId><version>0.11.5</version><scope>runtime</scope></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-jackson</artifactId><version>0.11.5</version><scope>runtime</scope></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
        <dependency><groupId>org.springframework.security</groupId><artifactId>spring-security-test</artifactId><scope>test</scope></dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin><groupId>org.springframework.boot</groupId><artifactId>spring-boot-maven-plugin</artifactId></plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <configuration>
                    <source>${java.version}</source>
                    <target>${java.version}</target>
                    <annotationProcessorPaths>
                        <path><groupId>org.projectlombok</groupId><artifactId>lombok</artifactId><version>${lombok.version}</version></path>
                        <path><groupId>org.mapstruct</groupId><artifactId>mapstruct-processor</artifactId><version>${mapstruct.version}</version></path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
            <plugin><groupId>org.flywaydb</groupId><artifactId>flyway-maven-plugin</artifactId><version>9.22.3</version></plugin>
        </plugins>
    </build>
</project>
EOF

# 2. Directory Structure
mkdir -p $PACKAGE_DIR/{config,security,exception,common/{dto,utils},modules/{asset,employee,vendor,maintenance,assignment,audit,notification,report,system}/{controller,service,repository,entity,dto,mapper,specification,enums,event,listener,aspect,annotation,backup}}
mkdir -p $RESOURCES_DIR/db/migration
mkdir -p src/test/java/com/ecr/ams

# 3. Main Application Class
cat << 'EOF' > $PACKAGE_DIR/AmsApplication.java
package com.ecr.ams;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableAsync
@EnableScheduling
public class AmsApplication {
    public static void main(String[] args) {
        SpringApplication.run(AmsApplication.class, args);
    }
}
EOF

# 4. Configuration Files
cat << 'EOF' > $RESOURCES_DIR/application.yml
spring:
  profiles:
    active: dev
  application:
    name: ams-backend
  jpa:
    open-in-view: false
EOF

cat << 'EOF' > $RESOURCES_DIR/application-dev.yml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/ams_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata
    username: root
    password: root
  jpa:
    hibernate:
      ddl-auto: update
    show-sql: true
  flyway:
    enabled: false
jwt:
  secret: YourSuperSecretBase64EncodedStringHere123456789012345678901234=
  expiration: 900000
app:
  storage:
    local:
      base-path: ./storage-dev
EOF

cat << 'EOF' > $RESOURCES_DIR/application-prod.yml
spring:
  datasource:
    url: \${SPRING_DATASOURCE_URL}
    username: \${SPRING_DATASOURCE_USERNAME}
    password: \${SPRING_DATASOURCE_PASSWORD}
  jpa:
    hibernate:
      ddl-auto: validate
  flyway:
    enabled: true
    locations: classpath:db/migration
jwt:
  secret: \${JWT_SECRET}
  expiration: 900000
app:
  storage:
    local:
      base-path: /opt/ams/storage
EOF

# 5. Common BaseEntity
cat << 'EOF' > $PACKAGE_DIR/common/BaseEntity.java
package com.ecr.ams.common;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.UuidGenerator;
import java.time.LocalDateTime;

@MappedSuperclass
@Getter @Setter
public abstract class BaseEntity {
    @Id @GeneratedValue(generator = "UUID") @UuidGenerator
    @Column(name = "id", updatable = false, nullable = false, length = 36)
    private String id;

    @CreationTimestamp @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
EOF

# 6. Asset Module Boilerplate
cat << 'EOF' > $PACKAGE_DIR/modules/asset/enums/AssetStatus.java
package com.ecr.ams.modules.asset.enums;
public enum AssetStatus { AVAILABLE, IN_USE, UNDER_REPAIR, DISPOSED }
EOF

cat << 'EOF' > $PACKAGE_DIR/modules/asset/entity/Asset.java
package com.ecr.ams.modules.asset.entity;
import com.ecr.ams.common.BaseEntity;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "assets", indexes = {
    @Index(name = "idx_asset_serial", columnList = "serialNumber", unique = true),
    @Index(name = "idx_asset_qr", columnList = "qrCode", unique = true)
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Asset extends BaseEntity {
    @NotBlank @Column(nullable = false, length = 150) private String name;
    @NotBlank @Column(nullable = false, length = 50) private String assetType;
    @NotBlank @Column(nullable = false, unique = true, length = 100) private String serialNumber;
    @NotNull @Column(nullable = false) private LocalDate purchaseDate;
    @NotNull @DecimalMin(value = "0.0", inclusive = true) @Column(nullable = false, precision = 12, scale = 2) private BigDecimal purchaseCost;
    @Column(name = "warranty_expiry_date") private LocalDate warrantyExpiryDate;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private AssetStatus status = AssetStatus.AVAILABLE;
    @NotBlank @Column(nullable = false, unique = true, length = 100) private String qrCode;
}
EOF

cat << 'EOF' > $PACKAGE_DIR/modules/asset/repository/AssetRepository.java
package com.ecr.ams.modules.asset.repository;
import com.ecr.ams.modules.asset.entity.Asset;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface AssetRepository extends JpaRepository<Asset, String>, JpaSpecificationExecutor<Asset> {
    Optional<Asset> findByQrCode(String qrCode);
    boolean existsBySerialNumber(String serialNumber);
    Page<Asset> findByStatus(AssetStatus status, Pageable pageable);
}
EOF

cat << 'EOF' > $PACKAGE_DIR/modules/asset/service/AssetService.java
package com.ecr.ams.modules.asset.service;
import com.ecr.ams.modules.asset.entity.Asset;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import com.ecr.ams.modules.asset.repository.AssetRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.UUID;

@Service @RequiredArgsConstructor
public class AssetService {
    private final AssetRepository assetRepository;

    @Transactional
    public Asset createAsset(Asset asset) {
        if (assetRepository.existsBySerialNumber(asset.getSerialNumber())) {
            throw new RuntimeException("Asset with this serial number already exists");
        }
        asset.setQrCode("AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        if (asset.getStatus() == null) asset.setStatus(AssetStatus.AVAILABLE);
        return assetRepository.save(asset);
    }

    @Transactional(readOnly = true)
    public Page<Asset> searchAssets(AssetStatus status, Pageable pageable) {
        return assetRepository.findByStatus(status, pageable);
    }
}
EOF

cat << 'EOF' > $PACKAGE_DIR/modules/asset/controller/AssetController.java
package com.ecr.ams.modules.asset.controller;
import com.ecr.ams.modules.asset.entity.Asset;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import com.ecr.ams.modules.asset.service.AssetService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/api/v1/assets") @RequiredArgsConstructor
public class AssetController {
    private final AssetService assetService;

    @PostMapping
    public ResponseEntity<Asset> createAsset(@RequestBody Asset asset) {
        return ResponseEntity.ok(assetService.createAsset(asset));
    }

    @GetMapping
    public ResponseEntity<Page<Asset>> searchAssets(
            @RequestParam(required = false) AssetStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(assetService.searchAssets(status, PageRequest.of(page, size)));
    }
}
EOF

# 7. Exception Handling
cat << 'EOF' > $PACKAGE_DIR/exception/ResourceNotFoundException.java
package com.ecr.ams.exception;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;
@ResponseStatus(HttpStatus.NOT_FOUND)
public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String message) { super(message); }
}
EOF

# 8. Security Config
cat << 'EOF' > $PACKAGE_DIR/security/SecurityConfig.java
package com.ecr.ams.security;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

@Configuration @EnableWebSecurity
public class SecurityConfig {
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/v1/auth/**", "/v3/api-docs/**", "/swagger-ui/**").permitAll()
                .anyRequest().authenticated()
            )
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
        return http.build();
    }
}
EOF

# 9. Flyway Baseline Migration
cat << 'EOF' > $RESOURCES_DIR/db/migration/V1__init_schema.sql
-- Baseline migration for Flyway. 
-- Actual tables are managed by Hibernate ddl-auto=update in dev, 
-- but this ensures Flyway history table is created for prod validation.
CREATE TABLE IF NOT EXISTS flyway_schema_history (
    installed_rank INT NOT NULL,
    version VARCHAR(50),
    description VARCHAR(200) NOT NULL,
    type VARCHAR(20) NOT NULL,
    script VARCHAR(1000) NOT NULL,
    checksum INT,
    installed_by VARCHAR(100) NOT NULL,
    installed_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    execution_time INT NOT NULL,
    success BOOLEAN NOT NULL,
    PRIMARY KEY (installed_rank)
);
EOF

echo "========================================="
echo " Project Generation Complete!"
echo " Navigate to '$PROJECT_NAME' and run:"
echo "   chmod +x ../setup.sh"
echo "   ../setup.sh"
echo "========================================="