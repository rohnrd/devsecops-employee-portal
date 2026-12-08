package com.devsecops.portal;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record EmployeeDTO(
 @NotBlank @Size(max=80) String firstName,
 @NotBlank @Size(max=80) String lastName,
 @NotBlank @Email @Size(max=254) String email,
 @NotBlank @Size(max=80) String department,
 @NotNull @DecimalMin("0.00") @Digits(integer=12,fraction=2) BigDecimal salary,
 @NotNull @PastOrPresent LocalDate hireDate) {}
