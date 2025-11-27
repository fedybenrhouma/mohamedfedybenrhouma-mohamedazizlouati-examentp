package org.isetn.entities;

import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
public class Classe {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long codClass;
    
    @Column(nullable = false, length = 50)
    private String nomClass;
    
    private Integer nbrEtud;
    
    @ManyToOne
    @JoinColumn(name = "codDept")
    private Departement departement;
    
    @OneToMany(mappedBy = "classe", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<Etudiant> etudiants;
}