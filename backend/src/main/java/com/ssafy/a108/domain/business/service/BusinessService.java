package com.ssafy.a108.domain.business.service;

import com.ssafy.a108.domain.business.dto.request.BusinessRegisterRequest;
import com.ssafy.a108.domain.business.dto.response.BusinessLoginResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessRegisterResponse;
import com.ssafy.a108.global.common.dto.request.LoginRequest;

public interface BusinessService {

    BusinessRegisterResponse register(BusinessRegisterRequest request);

    BusinessLoginResponse login(LoginRequest request);

    void logout(String accessToken);

}
