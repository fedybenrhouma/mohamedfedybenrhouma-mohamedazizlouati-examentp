package org.isetn.controller;

import org.isetn.entities.Classe;
import org.isetn.entities.Etudiant;
import org.isetn.repository.ClasseRepository;
import org.isetn.repository.EtudiantRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api")
public class EtudiantController {

    @Autowired
    private EtudiantRepository etudiantRepository;

    @Autowired
    private ClasseRepository classeRepository;

    @GetMapping("/etudiants")
    public List<Etudiant> getAllEtudiants() {
        return etudiantRepository.findAll();
    }

    @GetMapping("/etudiants/classe/{classeId}")
    public ResponseEntity<?> getEtudiantsByClasse(@PathVariable Long classeId) {
        Classe classe = classeRepository.findById(classeId).orElse(null);
        if (classe == null) {
            return ResponseEntity.notFound().build();
        }
        List<Etudiant> etudiants = etudiantRepository.findByClasse(classe);
        return ResponseEntity.ok(etudiants);
    }

    @GetMapping("/etudiants/{id}")
    public ResponseEntity<Etudiant> getEtudiantById(@PathVariable Long id) {
        return etudiantRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/etudiants")
    public Etudiant createEtudiant(@RequestBody Etudiant etudiant) {
        return etudiantRepository.save(etudiant);
    }
}