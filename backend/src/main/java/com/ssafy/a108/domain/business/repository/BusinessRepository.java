package com.ssafy.a108.domain.business.repository;

import com.ssafy.a108.domain.business.entity.Business;
import org.springframework.data.jpa.repository.JpaRepository;

public interface BusinessRepository extends JpaRepository<Business, Integer> {

    boolean existsByBusinessNumber(String businessNumber);
}