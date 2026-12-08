package com.devsecops.portal;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.*;
import org.springframework.http.*;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;
@Testcontainers @SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT)
class PortalIntegrationTest {
 @Container static PostgreSQLContainer<?> db=new PostgreSQLContainer<>("postgres:17.6-bookworm");
 @DynamicPropertySource static void properties(DynamicPropertyRegistry r){r.add("spring.datasource.url",db::getJdbcUrl);r.add("spring.datasource.username",db::getUsername);r.add("spring.datasource.password",db::getPassword);}
 @Autowired TestRestTemplate http;
 @Test void lifecycleAndValidation(){var body=Map.of("firstName","Test","lastName","Synthetic","email","integration@example.test","department","QA","salary",100,"hireDate","2024-01-01");
 var created=http.postForEntity("/api/employees",body,Employee.class);assertEquals(HttpStatus.CREATED,created.getStatusCode());var location=created.getHeaders().getLocation();assertNotNull(location);
 try {assertEquals(HttpStatus.OK,http.getForEntity(location,Employee.class).getStatusCode());assertEquals(HttpStatus.CONFLICT,http.postForEntity("/api/employees",body,String.class).getStatusCode());var invalid=new java.util.HashMap<String,Object>(body);invalid.put("salary",-1);assertEquals(HttpStatus.BAD_REQUEST,http.postForEntity("/api/employees",invalid,String.class).getStatusCode());invalid.put("id",1);assertEquals(HttpStatus.BAD_REQUEST,http.postForEntity("/api/employees",invalid,String.class).getStatusCode());http.put(location,body);assertEquals("QA",http.getForObject(location,Employee.class).department);}
 finally {http.delete(location);}
 assertEquals(HttpStatus.NOT_FOUND,http.getForEntity(location,String.class).getStatusCode());assertEquals(HttpStatus.OK,http.getForEntity("/",String.class).getStatusCode());assertEquals(HttpStatus.OK,http.getForEntity("/actuator/health/readiness",String.class).getStatusCode()); }
}
