package com.example.salespaymentservice.controller;

import feign.FeignException;
import feign.RetryableException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class SalesPaymentErrors {

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ProblemDetail invalidDatabaseWrite() {
        return ProblemDetail.forStatusAndDetail(HttpStatus.CONFLICT,
                "Không thể lưu dữ liệu. Kiểm tra mã đơn, mã giao dịch, xe đang được giữ hoặc ràng buộc dữ liệu.");
    }

    @ExceptionHandler(FeignException.NotFound.class)
    public ProblemDetail downstreamNotFound(FeignException.NotFound ex) {
        return ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND,
                "Không tìm thấy dữ liệu tham chiếu ở service liên kết.");
    }

    @ExceptionHandler(RetryableException.class)
    public ProblemDetail downstreamUnavailable(RetryableException ex) {
        return ProblemDetail.forStatusAndDetail(HttpStatus.SERVICE_UNAVAILABLE,
                "Service liên kết hiện không phản hồi. Vui lòng thử lại sau.");
    }
}
