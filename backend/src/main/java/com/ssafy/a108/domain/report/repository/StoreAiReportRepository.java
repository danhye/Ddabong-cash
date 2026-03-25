package com.ssafy.a108.domain.report.repository;

import com.ssafy.a108.domain.report.entity.StoreAiReport;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface StoreAiReportRepository extends JpaRepository<StoreAiReport, Integer> {

    Optional<StoreAiReport> findTopByStore_StoreIdOrderByCreatedAtDesc(Integer storeId);
}
