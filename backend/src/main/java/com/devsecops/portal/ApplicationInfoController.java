package com.devsecops.portal;
import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.annotation.Value;
import java.util.Map;
@RestController public class ApplicationInfoController { @Value("${spring.profiles.active:local}") private String environment; @GetMapping("/api/application/info") public Map<String,String> info(){return Map.of("version","1.0.0","environment",environment);} }
