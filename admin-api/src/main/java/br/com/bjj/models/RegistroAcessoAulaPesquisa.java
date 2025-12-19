package br.com.bjj.models;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.time.LocalDateTime;
import java.util.Objects;

@Entity
@Table(name = "registro_acesso_aula_pesquisa")
@Getter
@Setter
public class RegistroAcessoAulaPesquisa implements Serializable {

    @Id
    @Column(name = "id")
    private String id;

    @ManyToOne
    @JoinColumn(name = "id_aula")
    private Aula aula;

    @Column(name = "data_hora_acesso")
    private LocalDateTime dataHoraAcesso;

    @ManyToOne
    @JoinColumn(name = "id_usuario")
    private Usuario usuario;

    @Override
    public boolean equals(Object o) {
        if (o == null || getClass() != o.getClass()) return false;
        RegistroAcessoAulaPesquisa that = (RegistroAcessoAulaPesquisa) o;
        return Objects.equals(id, that.id);
    }

    @Override
    public int hashCode() {
        return Objects.hashCode(id);
    }
}
