package com.ecr.ams.modules.asset.dto;

import com.ecr.ams.modules.asset.enums.AssetStatus;
import lombok.Builder;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
public class AssetResponse {
    private String id;
    private String name;
    private String assetType;
    private String serialNumber;
    private LocalDate purchaseDate;
    private BigDecimal purchaseCost;
    private AssetStatus status;
    private String qrCode;
    private LocalDateTime createdAt;
}
