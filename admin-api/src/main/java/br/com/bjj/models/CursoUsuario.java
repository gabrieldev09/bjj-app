package br.com.bjj.models;

import lombok.*;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;
import java.util.Objects;

@Entity
@Table(name = "curso_usuario")
@Getter
public class CursoUsuario implements Serializable {

    @Embeddable
    @Getter
    @Setter
    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    public static class Id implements Serializable {

        @Column(name = "id_curso")
        private String idCurso;

        @Column(name = "id_usuario")
        private String idUsuario;

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) return false;
            Id id = (Id) o;
            return Objects.equals(idCurso, id.idCurso) && Objects.equals(idUsuario, id.idUsuario);
        }

        @Override
        public int hashCode() {
            return Objects.hash(idCurso, idUsuario);
        }
    }

    @EmbeddedId
    @Setter
    private Id id;

    @ManyToOne
    @JoinColumn(name = "id_curso", insertable = false, updatable = false)
    private Curso curso;

    @ManyToOne
    @JoinColumn(name = "id_usuario", insertable = false, updatable = false)
    private Usuario usuario;

    @Column(name = "data_hora_matricula")
    @Setter
    private LocalDateTime dataHoraMatricula;

    @Column(name = "arquivado")
    @Setter
    private boolean arquivado;

    @Column(name = "baixado")
    @Setter
    private boolean baixar;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        CursoUsuario that = (CursoUsuario) o;
        return Objects.equals(id, that.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}