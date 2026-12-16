package com.ptit.shopeerewards.common;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
@Controller
public class HomeController {
 @GetMapping("/") public String home(){return "index";}
 @GetMapping("/auth") public String auth(){return "auth/index";}
 @GetMapping("/member") public String member(){return "member/index";}
 @GetMapping("/wallet") public String wallet(){return "wallet/index";}
 @GetMapping("/loyalty") public String loyalty(){return "loyalty/index";}
 @GetMapping("/cashback") public String cashback(){return "cashback/index";}
 @GetMapping("/voucher") public String voucher(){return "voucher/index";}
 @GetMapping("/promotion") public String promotion(){return "promotion/index";}
 @GetMapping("/admin") public String admin(){return "admin/index";}
 @GetMapping("/integration") public String integration(){return "integration/index";}
}
