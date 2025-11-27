package org.isetn;

import org.isetn.entities.*;
import org.isetn.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.text.SimpleDateFormat;
import java.util.Date;

@Component
public class DataInitializer implements CommandLineRunner {

    @Autowired
    private DepartementRepository departementRepository;

    @Autowired
    private ClasseRepository classeRepository;

    @Autowired
    private EtudiantRepository etudiantRepository;

    @Autowired
    private MatiereRepository matiereRepository;

    @Autowired
    private AbsenceRepository absenceRepository;

    @Override
    public void run(String... args) throws Exception {
        // Clear existing data (optional - comment out if you want to keep data)
        // absenceRepository.deleteAll();
        // etudiantRepository.deleteAll();
        // classeRepository.deleteAll();
        // departementRepository.deleteAll();
        // matiereRepository.deleteAll();

        // Check if data already exists
        if (departementRepository.count() > 0) {
            System.out.println("Data already initialized. Skipping...");
            return;
        }

        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

        // Create Departments
        Departement deptTI = new Departement();
        deptTI.setNomDept("TI");
        deptTI = departementRepository.save(deptTI);

        Departement deptGI = new Departement();
        deptGI.setNomDept("GI");
        deptGI = departementRepository.save(deptGI);

        // Create Classes
        Classe classeDSI33 = new Classe();
        classeDSI33.setNomClass("DSI33");
        classeDSI33.setNbrEtud(30);
        classeDSI33.setDepartement(deptTI);
        classeDSI33 = classeRepository.save(classeDSI33);

        Classe classeRSI31 = new Classe();
        classeRSI31.setNomClass("RSI31");
        classeRSI31.setNbrEtud(25);
        classeRSI31.setDepartement(deptTI);
        classeRSI31 = classeRepository.save(classeRSI31);

        Classe classeGLSI32 = new Classe();
        classeGLSI32.setNomClass("GLSI32");
        classeGLSI32.setNbrEtud(28);
        classeGLSI32.setDepartement(deptGI);
        classeGLSI32 = classeRepository.save(classeGLSI32);

        // Create Students
        Etudiant etudiant1 = new Etudiant();
        etudiant1.setNom("Ben Foulen1");
        etudiant1.setPrenom("Foulen1");
        etudiant1.setDateNais(sdf.parse("2000-01-15"));
        etudiant1.setLieuNais("Tunis");
        etudiant1.setClasse(classeDSI33);
        etudiant1 = etudiantRepository.save(etudiant1);

        Etudiant etudiant2 = new Etudiant();
        etudiant2.setNom("Ben Foulen2");
        etudiant2.setPrenom("Foulen2");
        etudiant2.setDateNais(sdf.parse("2001-03-20"));
        etudiant2.setLieuNais("Sousse");
        etudiant2.setClasse(classeDSI33);
        etudiant2 = etudiantRepository.save(etudiant2);

        Etudiant etudiant3 = new Etudiant();
        etudiant3.setNom("Ben Foulen3");
        etudiant3.setPrenom("Foulen3");
        etudiant3.setDateNais(sdf.parse("2000-06-10"));
        etudiant3.setLieuNais("Sfax");
        etudiant3.setClasse(classeRSI31);
        etudiant3 = etudiantRepository.save(etudiant3);

        // Create Subjects
        Matiere matiereAFCP = new Matiere();
        matiereAFCP.setIntMat("AFCP");
        matiereAFCP.setDescription("Framework Cross-platform");
        matiereAFCP = matiereRepository.save(matiereAFCP);

        Matiere matiereSOA = new Matiere();
        matiereSOA.setIntMat("SOA");
        matiereSOA.setDescription("Service Oriented Architecture");
        matiereSOA = matiereRepository.save(matiereSOA);

        Matiere matiereBD = new Matiere();
        matiereBD.setIntMat("BD");
        matiereBD.setDescription("Base de données");
        matiereBD = matiereRepository.save(matiereBD);

        // Create Absences for Etudiant1 (as per TP example)
        Absence absence1 = new Absence();
        absence1.setEtudiant(etudiant1);
        absence1.setMatiere(matiereAFCP);
        absence1.setDateA(sdf.parse("2025-11-11"));
        absence1.setNha(1.5);
        absenceRepository.save(absence1);

        Absence absence2 = new Absence();
        absence2.setEtudiant(etudiant1);
        absence2.setMatiere(matiereAFCP);
        absence2.setDateA(sdf.parse("2025-10-04"));
        absence2.setNha(4.5);
        absenceRepository.save(absence2);

        Absence absence3 = new Absence();
        absence3.setEtudiant(etudiant1);
        absence3.setMatiere(matiereSOA);
        absence3.setDateA(sdf.parse("2025-10-20"));
        absence3.setNha(1.5);
        absenceRepository.save(absence3);

        Absence absence4 = new Absence();
        absence4.setEtudiant(etudiant1);
        absence4.setMatiere(matiereSOA);
        absence4.setDateA(sdf.parse("2025-10-23"));
        absence4.setNha(3.0);
        absenceRepository.save(absence4);

        Absence absence5 = new Absence();
        absence5.setEtudiant(etudiant1);
        absence5.setMatiere(matiereSOA);
        absence5.setDateA(sdf.parse("2025-10-16"));
        absence5.setNha(3.0);
        absenceRepository.save(absence5);

        System.out.println("Sample data initialized successfully!");
    }
}