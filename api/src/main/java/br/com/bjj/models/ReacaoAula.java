package br.com.bjj.models;

import lombok.*;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;
import java.util.Objects;

@Entity
@Table(name = "reacao_aula")
@Getter
public class ReacaoAula implements Serializable {

    public enum TipoReacao {
        LIKE, DESLIKE
    }

    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    @Getter
    @Setter
    @Embeddable
    public static class Id implements Serializable {

        @Column(name = "id_aula")
        private String idAula;

        @Column(name = "id_usuario")
        private String idUsuario;

        @Override
        public boolean equals(Object o) {
            if (o == null || getClass() != o.getClass()) return false;
            Id id = (Id) o;
            return Objects.equals(idAula, id.idAula) && Objects.equals(idUsuario, id.idUsuario);
        }

        @Override
        public int hashCode() {
            return Objects.hash(idAula, idUsuario);
        }
    }

    @EmbeddedId
    @Setter
    private Id id;

    @Enumerated(EnumType.STRING)
    @Column(name = "tipo")
    @Setter
    private TipoReacao tipo;

    @ManyToOne
    @JoinColumn(name = "id_aula", insertable = false, updatable = false)
    private Aula aula;

    @ManyToOne
    @JoinColumn(name = "id_usuario", insertable = false, updatable = false)
    private Usuario usuario;

    @Column(name = "data_hora_reacao")
    @Setter
    private LocalDateTime dataHoraReacao;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        ReacaoAula that = (ReacaoAula) o;
        return Objects.equals(id, that.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
