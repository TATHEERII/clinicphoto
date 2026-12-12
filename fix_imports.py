import sys  
  
path = r'packages/posto_onboarding_template/lib/src/onboarding/onboarding_complete_page.dart'  
f = open(path, 'r', encoding='utf-8')  
content = f.read()  
f.close()  
content = content.replace(  
    'import \'package:posto_onboarding_template/src/core/localization/app_localization.dart\';' , 'import \'package:posto_onboarding_template/src/core/localization/app_localization.dart\';' + chr(10) + 'import \'package:posto_onboarding_template/src/widgets/responsive_container.dart\';' + chr(10))  
f = open(path, 'w', encoding='utf-8')  
f.write(content)  
f.close()  
print('Done')  
