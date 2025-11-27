package org.isetn.controller;

import org.isetn.entities.Classe;
import org.isetn.entities.Departement;
import org.isetn.repository.ClasseRepository;
import org.isetn.repository.DepartementRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api")
public class ClasseController {

    @Autowired
    private ClasseRepository classeRepository;

    @Autowired
    private DepartementRepository departementRepository;

    @GetMapping("/classes")
    public List<Classe> getAllClasses() {
        return classeRepository.findAll();
    }

    @GetMapping("/classes/departement/{deptId}")
    public ResponseEntity<?> getClassesByDepartement(@PathVariable Long deptId) {
        Departement departement = departementRepository.findById(deptId).orElse(null);
        if (departement == null) {
            return ResponseEntity.notFound().build();
        }
        List<Classe> classes = classeRepository.findByDepartement(departement);
        return ResponseEntity.ok(classes);
    }

    @GetMapping("/classes/{id}")
    public ResponseEntity<Classe> getClasseById(@PathVariable Long id) {
        return classeRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/classes")
    public Classe createClasse(@RequestBody Classe classe) {
        return classeRepository.save(classe);
    }
}