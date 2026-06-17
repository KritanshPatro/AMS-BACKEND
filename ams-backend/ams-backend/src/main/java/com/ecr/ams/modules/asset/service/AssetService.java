package com.ecr.ams.modules.asset.service;

import com.ecr.ams.exception.DuplicateResourceException;
import com.ecr.ams.exception.ResourceNotFoundException;
import com.ecr.ams.modules.asset.dto.AssetCreateRequest;
import com.ecr.ams.modules.asset.dto.AssetResponse;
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
    public AssetResponse createAsset(AssetCreateRequest request) {
        if (assetRepository.existsBySerialNumber(request.getSerialNumber())) {
            throw new DuplicateResourceException("Asset with serial number '" + request.getSerialNumber() + "' already exists");
        }
        Asset asset = new Asset();
        asset.setName(request.getName());
        asset.setAssetType(request.getAssetType());
        asset.setSerialNumber(request.getSerialNumber());
        asset.setPurchaseDate(request.getPurchaseDate());
        asset.setPurchaseCost(request.getPurchaseCost());
        asset.setQrCode("AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        asset.setStatus(AssetStatus.AVAILABLE);
        return mapToResponse(assetRepository.save(asset));
    }

    @Transactional(readOnly = true)
    public Page<AssetResponse> searchAssets(AssetStatus status, Pageable pageable) {
        Page<Asset> assets = (status == null) ? assetRepository.findAll(pageable) : assetRepository.findByStatus(status, pageable);
        return assets.map(this::mapToResponse);
    }

    // --- NEW: DELETE METHOD ---
    @Transactional
    public void deleteAsset(String id) {
        // Because of @Where(clause="is_deleted=false"), findById will return empty if already deleted
        Asset asset = assetRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Asset not found with id: " + id));
        
        // Calling delete() triggers the @SQLDelete annotation, updating is_deleted=true
        assetRepository.delete(asset);
    }

    private AssetResponse mapToResponse(Asset asset) {
        return AssetResponse.builder()
                .id(asset.getId()).name(asset.getName()).assetType(asset.getAssetType())
                .serialNumber(asset.getSerialNumber()).purchaseDate(asset.getPurchaseDate())
                .purchaseCost(asset.getPurchaseCost()).status(asset.getStatus())
                .qrCode(asset.getQrCode()).createdAt(asset.getCreatedAt()).build();
    }
}
