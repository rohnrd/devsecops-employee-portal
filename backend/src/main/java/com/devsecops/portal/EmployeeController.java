package com.devsecops.portal;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import org.springframework.data.domain.*;
import java.net.URI;
import java.util.Set;
@RestController @RequestMapping("/api/employees") @Validated public class EmployeeController {
 private final EmployeeService service; public EmployeeController(EmployeeService service){this.service=service;}
 @GetMapping public PageResponse<Employee> list(@RequestParam(defaultValue="") String search,@RequestParam(defaultValue="") String department,@RequestParam(defaultValue="0") @Min(0) int page,@RequestParam(defaultValue="10") @Min(1) @Max(100) int size,@RequestParam(defaultValue="id") String sort,@RequestParam(defaultValue="asc") String direction){
 if(!Set.of("id","firstName","lastName","email","department","salary","hireDate").contains(sort)||!Set.of("asc","desc").contains(direction)) throw new IllegalArgumentException("Invalid sort");
 return PageResponse.from(service.list(search,department,PageRequest.of(page,size,Sort.by(Sort.Direction.fromString(direction),sort)))); }
 @GetMapping("/{id}") public Employee get(@PathVariable @Positive Long id){return service.get(id);}
 @PostMapping public ResponseEntity<Employee> create(@Valid @RequestBody EmployeeDTO dto){ Employee e=service.create(dto);return ResponseEntity.created(URI.create("/api/employees/"+e.id)).body(e); }
 @PutMapping("/{id}") public Employee update(@PathVariable @Positive Long id,@Valid @RequestBody EmployeeDTO dto){return service.update(id,dto);}
 @DeleteMapping("/{id}") @ResponseStatus(HttpStatus.NO_CONTENT) public void delete(@PathVariable @Positive Long id){service.delete(id);}
}
