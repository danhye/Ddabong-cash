package com.ssafy.a108.domain.store.entity;

import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "menus")
public class Menu extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "menu_id")
    private Integer menuId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "store_id", nullable = false)
    private Store store;

    @Column(name = "menu_name", nullable = false, length = 100)
    private String menuName;

    @Column(name = "menu_image", length = 500)
    private String menuImage;

    @Column(name = "price", nullable = false)
    private Integer price;

    @Column(name = "menu_status", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private MenuStatus menuStatus;

    @Builder
    public Menu(Store store, String menuName, String menuImage, Integer price) {
        this.store = store;
        this.menuName = menuName;
        this.menuImage = menuImage;
        this.price = price;
        this.menuStatus = MenuStatus.SALE;
    }

    public void update(String menuName, String menuImage, Integer price) {
        this.menuName = menuName;
        this.menuImage = menuImage;
        this.price = price;
    }

    public void updateStatus(MenuStatus menuStatus) {
        this.menuStatus = menuStatus;
    }
}