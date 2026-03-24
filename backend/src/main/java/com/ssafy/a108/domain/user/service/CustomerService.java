package com.ssafy.a108.domain.user.service;

import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;

public interface CustomerService {

    CustomerRegisterResponse register(CustomerRegisterRequest request);

    CustomerLoginResponse login(LoginRequest request);

    void logout(String accessToken);
}
