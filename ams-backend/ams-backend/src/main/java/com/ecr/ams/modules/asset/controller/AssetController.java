package com.ecr.ams.modules.asset.controller;

import com.ecr.ams.common.dto.ApiResponse;
import com.ecr.ams.modules.asset.dto.AssetCreateRequest;
import com.ecr.ams.modules.asset.dto.AssetResponse;
import com.ecr.ams.modules.asset.enums.AssetStatus;
import com.ecr.ams.modules.asset.service.AssetService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/assets")
@RequiredArgsConstructor
public class AssetController {
    private final AssetService assetService;

    @PostMapping
    public ResponseEntity<ApiResponse<AssetResponse>> createAsset(@Valid @RequestBody AssetCreateRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Asset created successfully", assetService.createAsset(request)));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Page<AssetResponse>>> searchAssets(
            @RequestParam(required = false) AssetStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        if (size > 100) size = 100; 
        return ResponseEntity.ok(ApiResponse.success("Assets retrieved successfully", assetService.searchAssets(status, PageRequest.of(page, size))));
    }

    // --- NEW: DELETE ENDPOINT ---
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteAsset(@PathVariable String id) {
        assetService.deleteAsset(id);
        return ResponseEntity.ok(ApiResponse.success("Asset deleted successfully", null));
    }
}
