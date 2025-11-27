package org.isetn.repository;

import org.isetn.entities.Absence;
import org.isetn.entities.Classe;
import org.isetn.entities.Etudiant;
import org.isetn.entities.Matiere;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.rest.core.annotation.RepositoryRestResource;

import java.util.Date;
import java.util.List;

@RepositoryRestResource
public interface AbsenceRepository extends JpaRepository<Absence, Long> {
    List<Absence> findByEtudiant(Etudiant etudiant);
    
    @Query("SELECT a.matiere.intMat, a.matiere.codMat, SUM(a.nha) FROM Absence a WHERE a.etudiant = ?1 GROUP BY a.matiere")
    List<Object[]> getTotalAbsencesByMatiere(Etudiant etudiant);
    
    @Query("SELECT a FROM Absence a WHERE a.etudiant.classe = :classe AND a.matiere = :matiere AND a.dateA = :date")
    List<Absence> findByClasseAndMatiereAndDate(@Param("classe") Classe classe, @Param("matiere") Matiere matiere, @Param("date") Date date);
    
    @Query("SELECT a.etudiant, SUM(a.nha) FROM Absence a WHERE a.etudiant.classe = :classe AND a.matiere = :matiere GROUP BY a.etudiant")
    List<Object[]> getTotalAbsencesByClasseAndMatiere(@Param("classe") Classe classe, @Param("matiere") Matiere matiere);
}