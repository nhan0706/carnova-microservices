package com.example.vehicleservice.controller;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class CatalogErrors {
    @ExceptionHandler(DataIntegrityViolationException.class)
    public ProblemDetail invalidDatabaseWrite() {
        return ProblemDetail.forStatusAndDetail(HttpStatus.CONFLICT,
                "Không thể lưu dữ liệu. Kiểm tra slug, mã chi nhánh hoặc bản ghi được tham chiếu.");
    }
}
