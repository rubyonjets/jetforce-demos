from django.http import HttpResponse
from django.urls import path


def home(request):
    return HttpResponse("Hello from Django on Jetforce!", content_type="text/plain")


urlpatterns = [path("", home)]
