package br.com.bjj.rest.tokens;


import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.RemoverFcmTokenService;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/tokens")
@AllArgsConstructor
public class DeleteFcmTokenResource {
    

    private final RemoverFcmTokenService fcmTokenService;

    @RequestMapping(path = "/fcm", method = RequestMethod.DELETE)
    public ResponseEntity<?> remover(@AuthenticationPrincipal UsuarioAutenticado usuario) {
        fcmTokenService.remover(usuario.getUid());
        return ResponseEntity.status(HttpStatus.OK).build();
    }    
}
