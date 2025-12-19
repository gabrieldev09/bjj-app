package br.com.bjj.models;

import lombok.*;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Entity
@Table(name = "favorito")
@Getter
public class Favorito implements Serializable {

    @Embeddable
    @Getter
    @Setter
    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    public static class Id implements Serializable {

        @Column(name = "id_usuario")
        private String idUsuario;

        @Column(name = "id_aula")
        private String idAula;

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) return false;
            Id id = (Id) o;
            return Objects.equals(idUsuario, id.idUsuario) && Objects.equals(idAula, id.idAula);
        }

        @Override
        public int hashCode() {
            return Objects.hash(idUsuario, idAula);
        }
    }

    @EmbeddedId
    @Setter
    private Id id;

    @ManyToOne
    @JoinColumn(name = "id_aula", insertable = false, updatable = false)
    private Aula aula;

    @ManyToOne
    @JoinColumn(name = "id_usuario", insertable = false, updatable = false)
    private Usuario usuario;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        Favorito favorito = (Favorito) o;
        return Objects.equals(id, favorito.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
