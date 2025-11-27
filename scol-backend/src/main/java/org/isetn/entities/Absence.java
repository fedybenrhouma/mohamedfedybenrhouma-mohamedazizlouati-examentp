package org.isetn.entities;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
public class Absence {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "nce", nullable = false)
    private Etudiant etudiant;
    
    @ManyToOne
    @JoinColumn(name = "codMat", nullable = false)
    private Matiere matiere;
    
    @Temporal(TemporalType.DATE)
    @Column(nullable = false)
    private Date dateA;
    
    @Column(nullable = false)
    private Double nha; // Nombre d'heures d'absence
}