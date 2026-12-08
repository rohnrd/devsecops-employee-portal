CREATE TABLE employees (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 first_name VARCHAR(80) NOT NULL CHECK (length(trim(first_name))>0),
 last_name VARCHAR(80) NOT NULL CHECK (length(trim(last_name))>0),
 email VARCHAR(254) NOT NULL UNIQUE,
 department VARCHAR(80) NOT NULL CHECK (length(trim(department))>0),
 salary NUMERIC(14,2) NOT NULL CHECK (salary>=0),
 hire_date DATE NOT NULL
);
CREATE UNIQUE INDEX employees_email_lower_idx ON employees (lower(email));
CREATE INDEX employees_department_idx ON employees (department);
