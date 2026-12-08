package com.devsecops.portal;
import org.springframework.web.bind.annotation.*;
import java.util.Map;
@RestController public class DashboardController { private final EmployeeService service; public DashboardController(EmployeeService s){service=s;} @GetMapping("/api/dashboard/summary") public Map<String,Object> summary(){return service.summary();} }
