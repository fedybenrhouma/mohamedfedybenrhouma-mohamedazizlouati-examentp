package org.isetn.controller;

import org.isetn.entities.Absence;
import org.isetn.entities.Classe;
import org.isetn.entities.Etudiant;
import org.isetn.entities.Matiere;
import org.isetn.repository.AbsenceRepository;
import org.isetn.repository.ClasseRepository;
import org.isetn.repository.EtudiantRepository;
import org.isetn.repository.MatiereRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.text.SimpleDateFormat;
import java.util.*;
import java.util.stream.Collectors;

@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/api")
public class AbsenceController {

    @Autowired
    private AbsenceRepository absenceRepository;

    @Autowired
    private EtudiantRepository etudiantRepository;

    @Autowired
    private ClasseRepository classeRepository;

    @Autowired
    private MatiereRepository matiereRepository;

    // Get all absences
    @GetMapping("/absences")
    public List<Absence> getAllAbsences() {
        return absenceRepository.findAll();
    }

    // Get absences by student ID
    @GetMapping("/absences/etudiant/{nce}")
    public ResponseEntity<?> getAbsencesByEtudiant(@PathVariable Long nce) {
        Etudiant etudiant = etudiantRepository.findById(nce).orElse(null);
        if (etudiant == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Student not found");
        }
        List<Absence> absences = absenceRepository.findByEtudiant(etudiant);
        return ResponseEntity.ok(absences);
    }

    // Get absence statistics (total hours by subject)
    @GetMapping("/absences/statistics/{nce}")
    public ResponseEntity<?> getAbsenceStatistics(@PathVariable Long nce) {
        Etudiant etudiant = etudiantRepository.findById(nce).orElse(null);
        if (etudiant == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Student not found");
        }

        List<Object[]> stats = absenceRepository.getTotalAbsencesByMatiere(etudiant);
        
        // Convert to a more readable format
        List<Map<String, Object>> formattedStats = new ArrayList<>();
        double totalAbsences = 0.0;
        
        for (Object[] stat : stats) {
            Map<String, Object> item = new HashMap<>();
            item.put("codMat", stat[1]);  // codMat
            item.put("intMat", stat[0]);  // intMat
            item.put("totalNHA", stat[2]); // total hours
            formattedStats.add(item);
            totalAbsences += ((Number) stat[2]).doubleValue();
        }
        
        Map<String, Object> result = new HashMap<>();
        result.put("etudiant", etudiant);
        result.put("statistics", formattedStats);
        result.put("totalAbsences", totalAbsences);
        
        return ResponseEntity.ok(result);
    }

    // Get absences for a class by subject and date (Question 7)
    @GetMapping("/absences/class/{codClass}/matiere/{codMat}")
    public ResponseEntity<?> getAbsencesByClasseAndMatiere(
            @PathVariable Long codClass,
            @PathVariable Long codMat,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") Date date) {
        
        Classe classe = classeRepository.findById(codClass).orElse(null);
        if (classe == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Class not found");
        }
        
        Matiere matiere = matiereRepository.findById(codMat).orElse(null);
        if (matiere == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Subject not found");
        }
        
        List<Absence> absences = absenceRepository.findByClasseAndMatiereAndDate(classe, matiere, date);
        
        // Format the result
        SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");
        Map<String, Object> result = new HashMap<>();
        result.put("classe", classe.getNomClass());
        result.put("departement", classe.getDepartement().getNomDept());
        result.put("matiere", matiere.getIntMat());
        result.put("date", sdf.format(date));
        
        List<Map<String, Object>> absenceList = absences.stream().map(a -> {
            Map<String, Object> absenceData = new HashMap<>();
            absenceData.put("nom", a.getEtudiant().getNom());
            absenceData.put("prenom", a.getEtudiant().getPrenom());
            absenceData.put("nha", a.getNha());
            return absenceData;
        }).collect(Collectors.toList());
        
        result.put("absences", absenceList);
        
        return ResponseEntity.ok(result);
    }

    // Get total absences for a class by subject (all dates)
    @GetMapping("/absences/class/{codClass}/matiere/{codMat}/total")
    public ResponseEntity<?> getTotalAbsencesByClasseAndMatiere(
            @PathVariable Long codClass,
            @PathVariable Long codMat) {
        
        Classe classe = classeRepository.findById(codClass).orElse(null);
        if (classe == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Class not found");
        }
        
        Matiere matiere = matiereRepository.findById(codMat).orElse(null);
        if (matiere == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Subject not found");
        }
        
        List<Object[]> absenceStats = absenceRepository.getTotalAbsencesByClasseAndMatiere(classe, matiere);
        
        // Format the result
        Map<String, Object> result = new HashMap<>();
        result.put("classe", classe.getNomClass());
        result.put("departement", classe.getDepartement().getNomDept());
        result.put("matiere", matiere.getIntMat());
        
        List<Map<String, Object>> studentAbsences = new ArrayList<>();
        for (Object[] stat : absenceStats) {
            Etudiant etudiant = (Etudiant) stat[0];
            Double totalNHA = ((Number) stat[1]).doubleValue();
            
            Map<String, Object> studentData = new HashMap<>();
            studentData.put("nom", etudiant.getNom());
            studentData.put("prenom", etudiant.getPrenom());
            studentData.put("totalNHA", totalNHA);
            studentAbsences.add(studentData);
        }
        
        result.put("absences", studentAbsences);
        
        return ResponseEntity.ok(result);
    }

    // Create new absence
    @PostMapping("/absences")
    public ResponseEntity<?> createAbsence(@RequestBody Absence absence) {
        try {
            Absence savedAbsence = absenceRepository.save(absence);
            return ResponseEntity.ok(savedAbsence);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Failed to create absence: " + e.getMessage());
        }
    }

    // Update absence
    @PutMapping("/absences/{id}")
    public ResponseEntity<?> updateAbsence(@PathVariable Long id, @RequestBody Absence absence) {
        if (!absenceRepository.existsById(id)) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Absence not found");
        }
        
        absence.setId(id);
        Absence updatedAbsence = absenceRepository.save(absence);
        return ResponseEntity.ok(updatedAbsence);
    }

    // Delete absence
    @DeleteMapping("/absences/{id}")
    public ResponseEntity<?> deleteAbsence(@PathVariable Long id) {
        if (!absenceRepository.existsById(id)) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Absence not found");
        }
        
        absenceRepository.deleteById(id);
        return ResponseEntity.ok("Absence deleted successfully");
    }
}