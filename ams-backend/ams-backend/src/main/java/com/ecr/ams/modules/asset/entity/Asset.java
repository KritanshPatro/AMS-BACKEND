package com.ecr.ams.modules.asset.entity;

import com.ecr.ams.common.BaseEntity;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;
import org.hibernate.annotations.SQLDelete;
import org.hibernate.annotations.Where;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "assets", indexes = {
    @Index(name = "idx_asset_serial", columnList = "serialNumber", unique = true),
    @Index(name = "idx_asset_qr", columnList = "qrCode", unique = true)
})
// Intercept DELETE and turn it into an UPDATE
@SQLDelete(sql = "UPDATE assets SET is_deleted = true, deleted_at = NOW() WHERE id = ?")
// Automatically hide deleted records from all SELECT queries
@Where(clause = "is_deleted = false")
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
