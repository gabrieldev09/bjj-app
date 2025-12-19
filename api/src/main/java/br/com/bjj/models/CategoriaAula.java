package br.com.bjj.models;

import lombok.*;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Entity
@Table(name = "categoria_aula")
@Getter
public class CategoriaAula implements Serializable {

    @Embeddable
    @Getter
    @Setter
    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    public static class Id implements Serializable {

        @Column(name = "id_categoria")
        private String idCategoria;

        @Column(name = "id_aula")
        private String idAula;

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) return false;
            Id id = (Id) o;
            return Objects.equals(idCategoria, id.idCategoria) && Objects.equals(idAula, id.idAula);
        }

        @Override
        public int hashCode() {
            return Objects.hash(idCategoria, idAula);
        }
    }

    @EmbeddedId
    @Setter
    private Id id;

    @ManyToOne
    @JoinColumn(name = "id_categoria", insertable = false, updatable = false)
    private Categoria categoria;

    @ManyToOne
    @JoinColumn(name = "id_aula", insertable = false, updatable = false)
    private Aula aula;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        CategoriaAula that = (CategoriaAula) o;
        return Objects.equals(id, that.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
