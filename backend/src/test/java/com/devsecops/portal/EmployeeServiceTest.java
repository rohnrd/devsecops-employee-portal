package com.devsecops.portal;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;
class EmployeeServiceTest {
 EmployeeDTO dto=new EmployeeDTO("A","B","a@example.test","QA",new BigDecimal("100.00"),LocalDate.of(2024,1,1));
 @Test void duplicateRejected(){var repo=mock(EmployeeRepository.class);when(repo.existsByEmailIgnoreCase(dto.email())).thenReturn(true);assertThrows(DuplicateEmailException.class,()->new EmployeeService(repo).create(dto));verify(repo,never()).saveAndFlush(any());}
 @Test void missingRecord(){var repo=mock(EmployeeRepository.class);when(repo.findById(42L)).thenReturn(Optional.empty());assertThrows(ResourceNotFoundException.class,()->new EmployeeService(repo).get(42L));}
 @Test void createMapsData(){var repo=mock(EmployeeRepository.class);when(repo.saveAndFlush(any())).thenAnswer(i->i.getArgument(0));var e=new EmployeeService(repo).create(dto);assertNull(e.id);assertEquals(dto.email(),e.email);assertEquals(dto.salary(),e.salary);}
 @Test void deleteChecksExistence(){var repo=mock(EmployeeRepository.class);assertThrows(ResourceNotFoundException.class,()->new EmployeeService(repo).delete(42L));verify(repo,never()).delete(any(Employee.class));}

 @Test void updatePreservesIdAndNormalizesFields(){var repo=mock(EmployeeRepository.class);var existing=new Employee();existing.id=7L;when(repo.findById(7L)).thenReturn(Optional.of(existing));when(repo.saveAndFlush(any())).thenAnswer(i->i.getArgument(0));var input=new EmployeeDTO(" Avery "," Synthetic "," A@EXAMPLE.TEST "," QA ",dto.salary(),dto.hireDate());var updated=new EmployeeService(repo).update(7L,input);assertEquals(7L,updated.id);assertEquals("a@example.test",updated.email);assertEquals("Avery",updated.firstName);assertEquals("QA",updated.department);}
 @Test void updateRejectsAnotherEmployeesEmail(){var repo=mock(EmployeeRepository.class);when(repo.findById(7L)).thenReturn(Optional.of(new Employee()));when(repo.existsByEmailIgnoreCaseAndIdNot(dto.email(),7L)).thenReturn(true);assertThrows(DuplicateEmailException.class,()->new EmployeeService(repo).update(7L,dto));verify(repo,never()).saveAndFlush(any());}
 @Test void deleteExistingRecord(){var repo=mock(EmployeeRepository.class);var e=new Employee();e.id=7L;when(repo.findById(7L)).thenReturn(Optional.of(e));new EmployeeService(repo).delete(7L);verify(repo).delete(e);}
}
