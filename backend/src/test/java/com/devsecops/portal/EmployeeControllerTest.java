package com.devsecops.portal;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.http.MediaType;
import org.springframework.data.domain.*;
import java.util.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest({EmployeeController.class, DashboardController.class, ApplicationInfoController.class})
class EmployeeControllerTest {
 @Autowired MockMvc mvc;
 @MockitoBean EmployeeService service;
 private final String valid="""
 {"firstName":"Avery","lastName":"Synthetic","email":"avery@example.test","department":"QA","salary":100.00,"hireDate":"2024-01-01"}
 """;
 private Employee employee(){var e=new Employee();e.id=7L;e.firstName="Avery";return e;}
 @Test void createReturnsLocationAndSecurityHeaders() throws Exception {
  when(service.create(any())).thenReturn(employee());
  mvc.perform(post("/api/employees").contentType(MediaType.APPLICATION_JSON).content(valid)).andExpect(status().isCreated()).andExpect(header().string("Location","/api/employees/7")).andExpect(header().string("X-Content-Type-Options","nosniff")).andExpect(header().string("X-Frame-Options","DENY")).andExpect(jsonPath("$.id").value(7));
 }
 @Test void rejectsInvalidFieldsAndClientId() throws Exception {
  for(String body:List.of(valid.replace("avery@example.test","invalid"),valid.replace("Avery",""),valid.replace("Synthetic",""),valid.replace("QA",""),valid.replace("100.00","-1"),valid.replace("2024-01-01","2999-01-01"),valid.replace("{","{\"id\":7,"))){
   mvc.perform(post("/api/employees").contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isBadRequest()).andExpect(jsonPath("$.status").value(400));
  }
  verify(service,never()).create(any());
 }
 @Test void getAndMissingRecord() throws Exception {
  when(service.get(7L)).thenReturn(employee());
  mvc.perform(get("/api/employees/7")).andExpect(status().isOk()).andExpect(jsonPath("$.firstName").value("Avery"));
  when(service.get(8L)).thenThrow(new ResourceNotFoundException("Employee not found"));
  mvc.perform(get("/api/employees/8")).andExpect(status().isNotFound()).andExpect(jsonPath("$.message").value("Employee not found"));
 }
 @Test void invalidIdAndPaging() throws Exception {
  for(String path:List.of("/api/employees/-1","/api/employees/not-a-number","/api/employees?size=101","/api/employees?page=-1","/api/employees?sort=unknown","/api/employees?direction=invalid")) mvc.perform(get(path)).andExpect(status().isBadRequest());
 }
 @Test void searchAndDepartmentPaging() throws Exception {
  when(service.list(eq("Avery"),eq("QA"),any())).thenReturn(new PageImpl<>(List.of(employee()),PageRequest.of(0,10),1));
  mvc.perform(get("/api/employees").param("search","Avery").param("department","QA").param("sort","firstName")).andExpect(status().isOk()).andExpect(jsonPath("$.totalElements").value(1));
  verify(service).list(eq("Avery"),eq("QA"),argThat(p->p.getSort().getOrderFor("firstName")!=null && p.getPageSize()==10));
 }
 @Test void updateAndDelete() throws Exception {
  when(service.update(eq(7L),any())).thenReturn(employee());
  mvc.perform(put("/api/employees/7").contentType(MediaType.APPLICATION_JSON).content(valid)).andExpect(status().isOk());
  mvc.perform(delete("/api/employees/7")).andExpect(status().isNoContent());verify(service).delete(7L);
 }
 @Test void conflictAndUnexpectedErrorsAreSanitized() throws Exception {
  when(service.create(any())).thenThrow(new DuplicateEmailException("duplicate"));
  mvc.perform(post("/api/employees").contentType(MediaType.APPLICATION_JSON).content(valid)).andExpect(status().isConflict());
  when(service.get(7L)).thenThrow(new RuntimeException("private-internal-data"));
  mvc.perform(get("/api/employees/7")).andExpect(status().isInternalServerError()).andExpect(jsonPath("$.message").value("Request failed")).andExpect(jsonPath("$.trace").doesNotExist());
 }
 @Test void dashboardAndVersion() throws Exception {
  when(service.summary()).thenReturn(Map.of("totalEmployees",1,"totalDepartments",1,"departments",List.of(Map.of("name","QA","count",1))));
  mvc.perform(get("/api/dashboard/summary")).andExpect(status().isOk()).andExpect(jsonPath("$.totalEmployees").value(1));
  mvc.perform(get("/api/application/info")).andExpect(status().isOk()).andExpect(jsonPath("$.version").value("1.0.0"));
 }
}
