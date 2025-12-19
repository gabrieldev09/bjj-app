package br.com.bjj.models;

import lombok.*;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDate;
import java.util.Objects;

@Entity
@Table(name = "aula_dia")
@Getter
@Setter
public class AulaDia implements Serializable {

    public enum PeriodoDia {
        MANHA, TARDE, NOITE
    }

    @Getter
    @Setter
    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    @Embeddable
    public static class Id implements Serializable {

        @Column(name = "data")
        private LocalDate data;

        @Enumerated(EnumType.STRING)
        @Column(name = "periodo")
        private PeriodoDia periodo;

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) return false;
            Id id = (Id) o;
            return Objects.equals(data, id.data) && periodo == id.periodo;
        }

        @Override
        public int hashCode() {
            return Objects.hash(data, periodo);
        }
    }

    @EmbeddedId
    private Id id;

    @Column(name = "enviada")
    private boolean enviada;

    @ManyToOne
    @JoinColumn(name = "id_aula")
    private Aula aula;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        AulaDia aulaDia = (AulaDia) o;
        return Objects.equals(id, aulaDia.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
