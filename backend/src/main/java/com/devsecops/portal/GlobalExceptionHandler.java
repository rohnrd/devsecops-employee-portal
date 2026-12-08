package com.devsecops.portal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.*;
import jakarta.validation.ConstraintViolationException;
import java.util.Map;
@RestControllerAdvice public class GlobalExceptionHandler {
 @ExceptionHandler(ResourceNotFoundException.class) ResponseEntity<?> missing(ResourceNotFoundException e){return error(404,e.getMessage());}
 @ExceptionHandler({DuplicateEmailException.class,DataIntegrityViolationException.class}) ResponseEntity<?> conflict(Exception e){return error(409,"Email already exists or data constraint violated");}
 @ExceptionHandler({MethodArgumentNotValidException.class,ConstraintViolationException.class,IllegalArgumentException.class,org.springframework.web.method.annotation.HandlerMethodValidationException.class,org.springframework.http.converter.HttpMessageNotReadableException.class,org.springframework.web.method.annotation.MethodArgumentTypeMismatchException.class}) ResponseEntity<?> invalid(Exception e){return error(400,"Invalid employee data or request parameters");}
 @ExceptionHandler(Exception.class) ResponseEntity<?> unexpected(Exception e){return error(500,"Request failed");}
 private ResponseEntity<?> error(int status,String message){return ResponseEntity.status(status).body(Map.of("status",status,"message",message));}
}
