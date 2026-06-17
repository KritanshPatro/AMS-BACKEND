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
