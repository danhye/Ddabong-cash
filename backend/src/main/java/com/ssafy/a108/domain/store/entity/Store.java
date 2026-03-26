package com.ssafy.a108.domain.store.entity;

import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "stores")
public class Store extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "store_id")
    private Integer storeId;

    @Column(name = "store_name", nullable = false, length = 100)
    private String storeName;

    @Column(name = "store_image", length = 500)
    private String storeImage;

    @Column(name = "store_tel1", nullable = false, length = 3)
    private String storeTel1;

    @Column(name = "store_tel2", nullable = false, length = 4)
    private String storeTel2;

    @Column(name = "store_tel3", nullable = false, length = 4)
    private String storeTel3;

    @Column(name = "store_default_address", nullable = false, length = 255)
    private String storeDefaultAddress;

    @Column(name = "store_detail_address", length = 255)
    private String storeDetailAddress;

    @Column(name = "store_status", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private StoreStatus storeStatus;

    @Column(name = "store_operate", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private StoreOperate storeOperate;

    @Column(name = "store_reward_amount", nullable = false)
    private Integer storeRewardAmount;

    @Column(name = "store_analysis_mode", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private StoreAnalysisMode storeAnalysisMode;

    @Column(name = "store_category", nullable = false, length = 20)
    private String storeCategory;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "business_id", nullable = false)
    private Business business;

    @Builder
    public Store(String storeName, String storeImage,
                 String storeTel1, String storeTel2, String storeTel3,
                 String storeDefaultAddress, String storeDetailAddress,
                 String storeCategory,
                 Integer storeRewardAmount, StoreAnalysisMode storeAnalysisMode,
                 Business business) {
        this.storeName = storeName;
        this.storeImage = storeImage;
        this.storeTel1 = storeTel1;
        this.storeTel2 = storeTel2;
        this.storeTel3 = storeTel3;
        this.storeDefaultAddress = storeDefaultAddress;
        this.storeDetailAddress = storeDetailAddress;
        this.storeCategory = storeCategory;
        this.storeRewardAmount = storeRewardAmount;
        this.storeAnalysisMode = storeAnalysisMode;
        this.storeStatus = StoreStatus.OPEN;
        this.storeOperate = StoreOperate.ACTIVE;
        this.business = business;
    }
}