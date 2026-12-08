package com.devsecops.portal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.domain.Specification;
import java.util.*;
@Service @Transactional public class EmployeeService {
 private final EmployeeRepository repository;
 public EmployeeService(EmployeeRepository repository) { this.repository=repository; }
 @Transactional(readOnly=true) public Page<Employee> list(String search,String department,Pageable pageable) {
 Specification<Employee> spec=(root,q,cb)->cb.conjunction();
 if(search!=null && !search.isBlank()) { String pattern="%"+search.toLowerCase(Locale.ROOT).replace("\\","\\\\").replace("%","\\%").replace("_","\\_")+"%";
 spec=spec.and((r,q,c)->c.or(c.like(c.lower(r.get("firstName")),pattern,'\\'),c.like(c.lower(r.get("lastName")),pattern,'\\'))); }
 if(department!=null && !department.isBlank()) spec=spec.and((r,q,c)->c.equal(r.get("department"),department));
 return repository.findAll(spec,pageable);
 }
 @Transactional(readOnly=true) public Employee get(Long id) { return repository.findById(id).orElseThrow(()->new ResourceNotFoundException("Employee not found")); }
 public Employee create(EmployeeDTO dto) { if(repository.existsByEmailIgnoreCase(dto.email().strip())) throw new DuplicateEmailException("Email already exists"); return save(new Employee(),dto); }
 public Employee update(Long id,EmployeeDTO dto) { Employee e=get(id); if(repository.existsByEmailIgnoreCaseAndIdNot(dto.email().strip(),id)) throw new DuplicateEmailException("Email already exists"); return save(e,dto); }
 private Employee save(Employee e,EmployeeDTO d) { e.firstName=d.firstName().strip();e.lastName=d.lastName().strip();e.email=d.email().strip().toLowerCase(Locale.ROOT);e.department=d.department().strip();e.salary=d.salary();e.hireDate=d.hireDate();return repository.saveAndFlush(e); }
 public void delete(Long id) { repository.delete(get(id)); }
 @Transactional(readOnly=true) public Map<String,Object> summary() { List<Object[]> groups=repositoryGroups();return Map.of("totalEmployees",repository.count(),"totalDepartments",groups.size(),"departments",groups.stream().map(row->Map.of("name",row[0],"count",row[1])).toList()); }
 @jakarta.persistence.PersistenceContext private jakarta.persistence.EntityManager em;
 private List<Object[]> repositoryGroups() { return em.createQuery("select e.department, count(e) from Employee e group by e.department order by e.department",Object[].class).getResultList(); }
}
