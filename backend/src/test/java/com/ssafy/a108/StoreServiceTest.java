package com.ssafy.a108;

import com.ssafy.a108.domain.store.service.StoreService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@Transactional
public class StoreServiceTest {

    @Autowired
    private StoreService storeService;

    @Test
    public void testGetStores() {
        try {
            storeService.getStores(0, 20);
            System.out.println("SUCCESS!!!");
        } catch (Exception e) {
            System.out.println("ERROR OCCURRED!!!");
            e.printStackTrace();
            throw e;
        }
    }
}
