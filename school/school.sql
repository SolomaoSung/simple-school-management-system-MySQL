-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `mydb` DEFAULT CHARACTER SET utf8 ;
USE `mydb` ;

-- -----------------------------------------------------
-- Table `mydb`.`Teachers`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`Teachers` (
  `idTeachers` INT NOT NULL AUTO_INCREMENT,
  `Tname` VARCHAR(45) NOT NULL,
  `T_Age` INT NULL,
  PRIMARY KEY (`idTeachers`))
ENGINE = InnoDB;

INSERT INTO Teachers (Tname, T_Age) VALUES 
	('Mario', 40),
    ('Andre', 35),
    ('Nancy', 47),
    ('Simone', 34),
    ('Emerson', 37),
    ('Mirela', 32);
SET SQL_SAFE_UPDATES = 1;
UPDATE Teachers t
JOIN (
    SELECT idSubjects, (@row := @row + 1) AS rn
    FROM Subjects, (SELECT @row := 0) r
) s ON s.rn = t.idTeachers
SET t.Subject_id = s.idSubjects;
-- -----------------------------------------------------
-- Table `mydb`.`Classes`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`Classes` (
  `idClasses` INT NOT NULL AUTO_INCREMENT,
  `Class_name` VARCHAR(45) NOT NULL,
  `Grade_level` INT NOT NULL,
  `Shift` ENUM('Morning', 'Afternoon', 'Evening') NOT NULL,
  `Teachers_id` INT NOT NULL,
  PRIMARY KEY (`idClasses`),
  INDEX `fk_Classes_Teachers1_idx` (`Teachers_id` ASC) VISIBLE,
  CONSTRAINT `fk_Classes_Teachers1`
    FOREIGN KEY (`Teachers_id`)
    REFERENCES `mydb`.`Teachers` (`idTeachers`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;
DROP TABLE Classes;
INSERT INTO Classes (Class_name, Grade_level, Shift, Teachers_id) VALUES 
	('Segundo Ano B',2,'Morning',3),
    ('Primeiro Ano A',1,'Morning',4),
    ('Primeiro Ano B',1, 'Morning',5),
    ('Terceiro Ano A',3,'Morning',6);
select * from classes;
SELECT * FROM Teachers JOIN Classes ON Teachers_id = idTeachers;
-- -----------------------------------------------------
-- Table `mydb`.`Students`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`Students` (
  `idStudents` INT NOT NULL AUTO_INCREMENT,
  `Sname` VARCHAR(45) NOT NULL,
  `S_Age` INT NOT NULL,
  `Class_id` INT NOT NULL,
  PRIMARY KEY (`idStudents`),
  INDEX `fk_Students_Classes1_idx` (`Class_id` ASC) VISIBLE,
  CONSTRAINT `fk_Students_Classes1`
    FOREIGN KEY (`Class_id`)
    REFERENCES `mydb`.`Classes` (`idClasses`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;

ALTER TABLE Students ADD COLUMN Class_id INT NOT NULL; 
ALTER TABLE Students ADD CONSTRAINT fk_Students_Classes1 FOREIGN KEY(Class_id) REFERENCES Classes(idClasses);
-- INSERT INTO Students (Sname, S_Age, Class_id) VALUES



SELECT Sname, S_Age, Class_name,Shift FROM Students
JOIN Classes ON idClasses = Class_id;
-- -----------------------------------------------------
-- Table `mydb`.`Subjects`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`Subjects` (
  `idSubjects` INT NOT NULL AUTO_INCREMENT,
  `Subject` VARCHAR(45) NOT NULL,
  PRIMARY KEY (`idSubjects`))
ENGINE = InnoDB;

INSERT INTO Subjects (Subject) VALUES ('Portugues'),
	('Matematica'),
    ('Ingles'),
    ('Biologia'),
    ('História'),
    ('Fisica'),
    ('Quimica'),
    ('Geografia');
-- -----------------------------------------------------
-- Table `mydb`.`Enrollments`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`Enrollments` (
  `Students_Grades_id` INT NOT NULL,
  `Subjects_Grades_id` INT NOT NULL,
  `Grades` INT NULL,
  PRIMARY KEY (`Students_Grades_id`, `Subjects_Grades_id`),
  INDEX `fk_Students_has_Subjects_Subjects1_idx` (`Subjects_Grades_id` ASC) VISIBLE,
  INDEX `fk_Students_has_Subjects_Students_idx` (`Students_Grades_id` ASC) VISIBLE,
  CONSTRAINT `fk_Students_has_Subjects_Students`
    FOREIGN KEY (`Students_Grades_id`)
    REFERENCES `mydb`.`Students` (`idStudents`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_Students_has_Subjects_Subjects1`
    FOREIGN KEY (`Subjects_Grades_id`)
    REFERENCES `mydb`.`Subjects` (`idSubjects`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;



-- AUTOMATIZAÇÃO DE INSERÇÃO DE DADOS ALEATORIOS
INSERT INTO Enrollments 
SELECT s.idStudents, sub.idSubjects, FLOOR(rand() * 11)
FROM Students s
CROSS JOIN Subjects sub;


SELECT Sname, Class_name, Subject, Grades FROM Enrollments
JOIN Students ON Students_Grades_id = idStudents
JOIN Classes ON Class_id = idClasses
JOIN Subjects ON Subjects_Grades_id = idSubjects;

-- -----------------------------------------------------
-- Table `mydb`.`TeacherSubjects`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `mydb`.`TeacherSubjects` (
  `IdSubjects` INT NOT NULL,
  `IdTeachers` INT NOT NULL,
  PRIMARY KEY (`IdSubjects`, `IdTeachers`),
  INDEX `fk_Subjects_has_Teachers_Teachers1_idx` (`IdTeachers` ASC) VISIBLE,
  INDEX `fk_Subjects_has_Teachers_Subjects1_idx` (`IdSubjects` ASC) VISIBLE,
  CONSTRAINT `fk_Subjects_has_Teachers_Subjects1`
    FOREIGN KEY (`IdSubjects`)
    REFERENCES `mydb`.`Subjects` (`idSubjects`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_Subjects_has_Teachers_Teachers1`
    FOREIGN KEY (`IdTeachers`)
    REFERENCES `mydb`.`Teachers` (`idTeachers`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;

select * from TeacherSubjects;

SHOW TABLES;
DESC SUBJECTS;

-- Pegando os nomes dos estudantes e as matérias nos quais eles tiraram 10
SELECT s.Sname, s.S_Age, c.Class_name, sub.Subject, e.Grades
	FROM Enrollments e
    JOIN Students s ON s.idStudents = e.Students_Grades_id
    JOIN Subjects sub ON sub.idSubjects = e.Subjects_Grades_id
    JOIN Classes c ON c.idClasses = s.Class_id
	WHERE e.Grades = 10;

-- Pega a média para cada matéria das Turmas (apenas Terceiro Ano B e Segundo Ano A possuem dados)
SELECT c.Class_name, t.Tname, sub.Subject, ROUND(AVG(e.grades),2) as Average_Grade
	FROM Classes c
    JOIN Students s ON s.Class_id = c.idClasses
    JOIN Enrollments e ON e.Students_Grades_id = s.idStudents
    JOIN Subjects sub ON sub.idSubjects = e.Subjects_Grades_id
    JOIN TeacherSubjects ts ON ts.IdSubjects = sub.idSubjects
    JOIN Teachers t ON t.idTeachers = ts.IdTeachers
    GROUP BY 
		c.Class_name, c.Grade_level, ts.idTeachers, sub.Subject
	ORDER BY
		c.Class_name, sub.Subject;

SELECT Subject, round(AVG(Grades),2) AS Media_nota
FROM Enrollments
JOIN Subjects ON idSubjects = Subjects_Grades_id
GROUP BY Subject
HAVING AVG(Grades) > 5;

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
