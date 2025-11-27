package org.isetn.repository;

import org.isetn.entities.Classe;
import org.isetn.entities.Departement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.rest.core.annotation.RepositoryRestResource;

import java.util.List;

@RepositoryRestResource
public interface ClasseRepository extends JpaRepository<Classe, Long> {
    List<Classe> findByDepartement(Departement departement);
}